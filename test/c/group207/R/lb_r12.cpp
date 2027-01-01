#include <functional>
#include <cstdio>
#include <vector>
#include <iterator>
namespace n10 {
struct Vs { int k; Vs() : k(7) { } Vs(int a, int b) : k(a * b) { } Vs(int a) : k(a) { } };
template <class T> T mk0() { return T(); } template <class T> T mk1() { return T(3); } template <class T> T mk2() { return T(4, 5); } template <class T> T mk3() { return T{}; } template <class T> T mk4() { return T{ 4, 6 }; }
template <class C> int f() { typedef std::iter_value_t<typename C::iterator> V; return mk0<V>().k * 10000 + mk1<V>().k * 1000 + mk2<V>().k * 100 + mk3<V>().k * 10 + mk4<V>().k; }
template <class C> int g(C &c) { using V = std::remove_reference_t<decltype(*c.begin())>; return mk0<V>().k + mk2<V>().k + V().k + V(2, 3).k; }
int go() { std::vector<Vs> v(2); printf("%d %d\n", f<std::vector<Vs>>(), g(v)); return 0; }
}
int main() {
  printf(" = %d\n", n10::go());
}
