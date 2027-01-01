// 1.6.214: an enumerator of a typedef enumeration, of a class and of a namespace is a value
#include <cstdio>
#include <utility>
#include <type_traits>
typedef enum { a0, a1 } X; enum class Y { b0 = 4, b1 }; namespace n { enum E { e0 = 7 }; } struct S { enum M { m0 = 3, m1 }; template <class T> static int k(T &&) { return std::is_lvalue_reference<T>::value; } int g() { return k(m1) * 10 + k(Y::b1); } };
int f(X &) { return 1; } int f(X &&) { return 2; } int f(const X &) { return 3; } template <class T> int k(T &&t) { return std::is_lvalue_reference<T>::value * 100 + (int)t; } template <class T> int c(const T &t) { return (int)t; }
int main() { X x = a1; const X cx = a1; printf("%d %d %d %d %d\n", f(a0), f(x), f(cx), k(a1), k(x)); printf("%d %d %d %d\n", k(n::e0), k(Y::b1), k(S::m1), S().g()); const X &r = a1; X &&rr = a0; auto &&q = a1; auto l = [](auto &&v) { return std::is_lvalue_reference<decltype(v)>::value; };
  printf("%d %d %d %d %d %d\n", r, rr, q, c(a1), (int)l(a1), (int)l(x)); std::pair<X, int> p(a1, 2); std::pair<X, int> u = std::make_pair(a0, 1); X m = true ? a0 : a1; X &w = x; w = a0; printf("%d %d %d %d\n", p.first, u.first, m, x); }
