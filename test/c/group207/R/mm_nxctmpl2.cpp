#include <cstdio>
#include <type_traits>
struct S { int v; S(int x = 0) : v(x) { throw 1; } ~S() {} }; template <class... A> struct Tp {};
template <class T2, class... B> void g(Tp<B...> y) noexcept(std::is_nothrow_constructible<T2, B...>::value) {}
template <class T2, class B> void h(B y) noexcept(sizeof(T2) == 1) {} template <class B> void k(B y) noexcept(sizeof(B) == 1) {} template <class B> void k2(B y) noexcept(std::is_nothrow_constructible<S, B>::value) {}
int main() { printf("%d", noexcept(g<S>(Tp<>()))); printf("%d%d%d%d%d", noexcept(h<S>(1)), noexcept(h<char>(1)), noexcept(k(1)), noexcept(k('a')), noexcept(k<int>(1))); printf("%d\n", noexcept(k2(1))); try { g<S>(Tp<>()); } catch (...) {} return 0; }
