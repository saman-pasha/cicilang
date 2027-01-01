// valid: templates of every kind named before and after
template<class T> struct A;
template<class T> struct B { A<T> *p; template<class U> struct M { U u; T t; }; M<int> m; template<class V> using MA = M<V>; MA<char> ma; B<T> *self; };
template<class T> struct A { T a; B<T> *b; };
template<template<class> class C, class T> struct D { C<T> c; };
template<class... Ts> struct P { };
template<class T, class... Ts> struct Q : P<Ts...> { T t; };
namespace n { template<class T> struct E { T e; struct I { T i; }; }; namespace m { template<class T> struct F { E<T> e; }; } template<class T> using G = m::F<T>; }
struct H { template<class T> struct N1 { T t; }; N1<int> a; N1<N1<char> > b; n::E<int>::I i; n::m::F<int> f; n::G<long> g; };
using namespace n;
E<int> e1; m::F<char> f1; G<int> g1;
struct K : E<int>, A<char> { E<char> k; };
template<class T> struct Outer { template<class U> struct In { U u; T t; }; template<class U> void f(In<U> i); In<T> it; };
template<class T> template<class U> void Outer<T>::f(In<U> i) { In<U> j = i; (void)j; }
template<class T> using Ptr = T *;
Ptr<int> pi; struct L { Ptr<int> p; Ptr<Ptr<int> > q; };
template<class T> T tf(A<T> a) { A<T> b = a; return b.a; }
template<class T> struct Fr { template<class U> friend struct Gr; int x; };
template<class U> struct Gr { Fr<U> f; };
int main() { B<int> b; D<A, int> d; Q<int, char> q; H h; K k; Outer<int> o; Outer<int>::In<char> oi; o.f(oi); struct Loc { A<int> a; B<char>::M<int> m; } l; A<int> a = {1, 0}; Gr<int> gr; (void)b; (void)d; (void)q; (void)h; (void)k; (void)l; (void)gr; return tf(a) - 1; }
