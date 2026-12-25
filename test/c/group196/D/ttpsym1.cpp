// clang++'s symbols of templates over packs of templates and of types, and over a library's template-id
#include <utility>
#include <vector>
extern "C" int printf(const char *, ...);
template <class T> struct A { T t; }; template <class T> struct B { T b; }; template <class T, class U = int> struct P {}; template <class... T> struct V {}; template <class T> struct O { template <class U> struct In { U u; }; };
template <template <class> class... Y> struct Z {}; template <template <class> class... Y> int g() { return sizeof...(Y); } template <template <class...> class... Y> int h() { return 10 + sizeof...(Y); } template <class T, template <class> class... Y> int f(Z<Y...>, T) { return 20 + sizeof...(Y); }
template <class... T> int e(V<T...>) { return 30 + sizeof...(T); } template <class... T> int d(V<B<T>...>, int) { return 40 + sizeof...(T); } template <class T> int c(std::vector<T> *) { return 50; } template <class T, class U> int b(const std::pair<T, U> &, std::pair<U, std::vector<T>> *) { return 60; }
template int g<A, B>(); template int g<>(); template int g<O<int>::In>(); template int h<A, P, V>(); template int f(Z<A, B>, int); template int e(V<int, char>); template int e(V<>); template int d(V<B<int>, B<char>>, int); template int c(std::vector<int> *); template int b(const std::pair<int, char> &, std::pair<char, std::vector<int>> *);
extern "C" { int g1() __asm__("_Z1gIJ1A1BEEiv"); int g2() __asm__("_Z1gITpTtTyEJEEiv"); int g3() __asm__("_Z1gIJN1OIiE2InEEEiv"); int h1() __asm__("_Z1hITpTtTpTyEJ1A1P1VEEiv"); int f1(Z<A, B>, int) __asm__("_Z1fIiJ1A1BEEi1ZIJDpT0_EET_");
  int e1(V<int, char>) __asm__("_Z1eIJicEEi1VIJDpT_EE"); int e2(V<>) __asm__("_Z1eIJEEi1VIJDpT_EE"); int d1(V<B<int>, B<char>>, int) __asm__("_Z1dIJicEEi1VIJDp1BIT_EEEi"); int c1(std::vector<int> *) __asm__("_Z1cIiEiPNSt3__16vectorIT_NS0_9allocatorIS2_EEEE");
  int b1(const std::pair<int, char> &, std::pair<char, std::vector<int>> *) __asm__("_Z1bIicEiRKNSt3__14pairIT_T0_EEPNS1_IS3_NS0_6vectorIS2_NS0_9allocatorIS2_EEEEEE"); }
int main() { std::pair<int, char> p; printf("%d %d %d %d %d\n", g1(), g2(), g3(), h1(), f1(Z<A, B>(), 1)); printf("%d %d %d %d %d\n", e1(V<int, char>()), e2(V<>()), d1(V<B<int>, B<char>>(), 1), c1(nullptr), b1(p, nullptr)); return 0; }
