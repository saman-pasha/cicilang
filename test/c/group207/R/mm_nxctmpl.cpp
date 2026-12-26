#include <cstdio>
#include <type_traits>
struct S { int v; S(int x = 0) : v(x) { throw 1; } ~S() {} }; template <class... A> struct Tp {};
template <class T2> struct P1 { T2 b; template <class... B> P1(Tp<B...> y) noexcept(std::is_nothrow_constructible<T2, B...>::value) {} };
template <class T2> struct P2 { T2 b; template <class... B> P2(Tp<B...> y) noexcept(std::is_nothrow_constructible_v<T2, B...>) {} };
template <class T2> struct P3 { T2 b; template <class B> P3(B y) noexcept(std::is_nothrow_constructible<T2, B>::value) {} };
struct P4 { template <class... B> P4(Tp<B...> y) noexcept(std::is_nothrow_constructible<S, B...>::value) {} };
template <class T2> struct P5 { template <class... B> void f(Tp<B...> y) noexcept(std::is_nothrow_constructible<T2, B...>::value) {} };
template <class T2, class... B> void g(Tp<B...> y) noexcept(std::is_nothrow_constructible<T2, B...>::value) {}
template <class T2> struct P6 { P6(int) noexcept(std::is_nothrow_constructible<T2>::value) {} }; template <class T2> struct P7 { P7(int) noexcept(sizeof(T2) == 1) {} };
int main() { printf("%d%d%d%d%d%d%d%d\n", noexcept(P1<S>(Tp<>())), noexcept(P2<S>(Tp<>())), noexcept(P3<S>(1)), noexcept(P4(Tp<>())), noexcept(P5<S>().f(Tp<>())), noexcept(g<S>(Tp<>())), noexcept(P6<S>(1)), noexcept(P7<S>(1))); return 0; }
