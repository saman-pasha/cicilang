template <class T> struct A : T { int a; };
template <class T, template <class> class U> struct B : U<T> { int b; };
template <class... Ts> struct P : Ts... { int p; };
struct X { struct I { int i; }; typedef I J; };
struct Y : X::I { };
struct Z : X { struct K : I { }; struct K2 : J { }; };
namespace n { struct D { int d; }; template <class T> struct E { T e; }; namespace m { struct F { }; } }
struct C1 : n::D { };
using namespace n;
struct C2 : D { };
struct C3 : E<int>, m::F { };
using W = X;
struct C4 : W { };
typedef X V;
struct C5 : private V, public virtual D { };
struct Fwd; struct Fwd { };
struct C6 : Fwd { };
template <class T> struct Q { struct In { T t; }; struct Der : In { }; };
template <class T> struct R : Q<T>::In { };
template <class T> struct R2 : Q<R2<T>> { };
struct Dc : decltype(X()) { };
int main() { struct L { int l; }; struct Mm : L { }; Mm m; m.l = 2; Z::K k; k.i = 3; Z::K2 k2; k2.i = 4; C3 c; c.e = 1; R<int> r; r.t = 5; return k.i + k2.i + c.e + r.t + m.l; }
