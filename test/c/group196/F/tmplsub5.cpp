extern "C" int printf(const char *, ...);
#include <type_traits>
enum E { E0, E1 }; enum class C { P, Q }; struct S { typedef int type; }; namespace n { enum F { F0 = 3 }; }
template <class X, class = void> struct has { static const int v = 0; }; template <class X> struct has<X, std::void_t<typename X::type>> { static const int v = 1; };
template <class X, class = typename X::type> int h(X a) { return 1; } int h(int a) { return a + 40; } int h(C) { return 5; }
template <class X> int first(X) { return X::F0; }
template <class T> auto g(T t) -> typename T::type { return 7; } template <class T> int g(T t, ...) { return 8; }
int main() { printf("%d %d %d %d\n", has<E>::v, has<C>::v, has<S>::v, has<int>::v); printf("%d %d %d %d %d\n", h(E1), h(C::Q), h(S()), h(n::F0), first(n::F0)); printf("%d %d\n", g(E1), g(C::P)); }
