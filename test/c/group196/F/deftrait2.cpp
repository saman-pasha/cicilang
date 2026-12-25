#include <type_traits>
#include <utility>
#include <cstdio>
struct N { N(int); };
struct Nn { int &r; };
template <class T> struct X : T { using T::T; };
struct I : N { using N::N; };
struct J { J() = default; J(int); };
struct Jm : J { using J::J; N n; };
struct Jr : J { using J::J; N n; int k; };
struct Jc : X<J> { using X<J>::X; };
struct Jo : J { using J::J; const int n = 4; };
struct Dl { Dl() = delete; Dl(int); };
struct Dd : Dl { using Dl::Dl; };
#define P(T) printf(#T " %d%d%d%d\n", std::is_default_constructible<T>::value, std::is_trivially_default_constructible<T>::value, std::is_nothrow_default_constructible<T>::value, std::is_constructible<T, int>::value)
int main() {
    P(I); P(J); P(X<J>); P(X<N>); P(Jm); P(Jr); P(Jc); P(Jo); P(Dd); P(X<Dl>); P(X<X<J>>);
}
