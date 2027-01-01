#include <cstdio>
namespace n1 {
struct S { long v; constexpr explicit S(long a) : v(a) {} constexpr S operator-() const { return S(-v); } constexpr long c() const { return v; } }; template <class T> struct M { long v; constexpr M(long a, int) : v(a) {} template <class U> constexpr M(const U &o) : v(o.c() * 1000) {} constexpr long c() const { return v; } }; constexpr S operator""_s(unsigned long long v) { return S(long(v)); } constexpr M<int> t[] = {-4_s}; static_assert(t[0].c() == -4000); int go() {  return 0; }
}
namespace n2 {
template <class P> struct Q { long v; constexpr explicit Q(long a) : v(a) {} constexpr Q operator-() const { return Q(-v); } constexpr long c() const { return v; } template <class U> constexpr Q(const Q<U> &o) : v(o.c() * 1000) {} }; constexpr Q<int> operator""_s(unsigned long long v) { return Q<int>(long(v)); } constexpr Q<char> t[] = {-4_s}; static_assert(t[0].c() == -4000); int go() {  return 0; }
}
namespace n3 {
template <class P> struct Q { long v; constexpr explicit Q(long a) : v(a) {} constexpr Q operator-() const { return Q(-v); } constexpr long c() const { return v; } template <class U> constexpr Q(const Q<U> &o) : v(o.c() * 1000) {} }; constexpr Q<int> f(long v) { return Q<int>(long(v)); } constexpr Q<char> t[] = {-f(4)}; static_assert(t[0].c() == -4000); int go() {  return 0; }
}
namespace n4 {
template <class T, int N> static int cnt(T (&)[N]); template <class A, int M> int cnt(A (&)[M]) { return M; }
template <int N> struct W { static const int v = N; }; template <int N> int f(W<N>); template <int K> int f(W<K>) { return K; } template <class T, int N> int g(T (*)[N], int (&)[N]); template <class U, int K> int g(U (*)[K], int (&)[K]) { return K; }
template <class T, T V> int h(W<V>); template <class U, U K> int h(W<K>) { return K; } template <template <class> class C, class T> int k(C<T>); template <template <class> class D, class U> int k(D<U>) { return 5; } template <class T> struct Z { }; template <class... Ts> int p(Ts...); template <class... Us> int p(Us... us) { return sizeof...(us); } template <int... Is> int q(W<Is>...); template <int... Js> int q(W<Js>...) { return sizeof...(Js); }
template <class T> auto r(T t) -> decltype(t + 1); template <class U> auto r(U u) -> decltype(u + 1) { return u + 1; } template <class T, int N> T s(T (&a)[N], int i = N); template <class U, int M> U s(U (&a)[M], int i) { return a[0] + i; }
int go() { int a[4] = {7}; W<3> w; Z<int> z; printf("%d %d %d %d %d %d %d\n", cnt(a), f(w), g(&a, a), h<int>(w), k(z), p(1, 2, 3), q(w, w)); printf("%d %d\n", r(4), s(a));  return 0; }
}
namespace n5 {
template <int N> struct W { static const int v = N; }; template <int... Js> int q(W<Js>...) { return sizeof...(Js); } int go() { W<3> w; printf("%d\n", q(w, w));  return 0; }
}
namespace n6 {
template <int N> struct W { static const int v = N; }; template <int... Is> int q(W<Is>...); template <int... Js> int q(W<Js>...) { return sizeof...(Js); } int go() { W<3> w; printf("%d\n", q(w, w));  return 0; }
}
namespace n7 {
template <int N> struct W { static const int v = N; }; template <int... Is> int q(W<Is>... ws); template <int... Is> int q(W<Is>... ws) { return sizeof...(Is) + (ws.v + ...); } int go() { W<3> w; printf("%d\n", q(w, w));  return 0; }
}
namespace n8 {
template <class T> struct V { T v; }; template <class... Is> int q(V<Is>... ws); template <class... Js> int q(V<Js>... ws) { return sizeof...(Js) + (ws.v + ...); } int go() { V<int> w{3}; V<char> c{1}; printf("%d\n", q(w, c));  return 0; }
}
namespace n9 {
template <int N> struct W { static const int v = N; }; struct F { template <int... Is> F(W<Is>...) : n(sizeof...(Is)) {} int n; template <int... Is> int m(const W<Is> &...) { return (Is + ... + 0); } template <int... Is> static int s(W<Is> &&...) { return (Is * ... * 1); } }; template <unsigned long... Ns> int arr(const int (&...a)[Ns]) { return (int)(Ns + ... + 0); } template <class T, unsigned long... Ns> int arr2(T (&...a)[Ns]) { return (int)(Ns * ... * 1); }
int go() { F f(W<1>{}, W<2>{}); W<4> w; printf("%d %d %d %d\n", f.n, f.m(w, W<5>{}), F::s(W<3>{}, W<2>{}), F::s()); int x[2] = {}, y[3] = {}; printf("%d %d %d\n", arr(x, y), arr2(x, y), arr2(y));  return 0; }
}
namespace n10 {
template <int N> struct W { static const int v = N; }; template <int... Is> int s(W<Is> &&...) { return (Is * ... * 1); } int go() { printf("%d\n", s(W<3>{}, W<2>{}));  return 0; }
}
namespace n11 {
template <int N> struct W { static const int v = N; }; struct F { template <int... Is> static int s(W<Is> &&...) { return (Is * ... * 1); } }; int go() { printf("%d\n", F::s(W<3>{}, W<2>{}));  return 0; }
}
namespace n12 {
template <int N> struct W { static const int v = N; }; struct F { template <int... Is> F(W<Is>...) : n(sizeof...(Is)) {} int n; template <int... Is> int m(const W<Is> &...) { return (Is + ... + 0); } }; int go() { W<4> w; F f(W<1>{}, W<2>{}); printf("%d %d\n", f.n, f.m(w, W<5>{}));  return 0; }
}
namespace n13 {
template <unsigned long... Ns> int arr(const int (&...a)[Ns]) { return (int)(Ns + ... + 0); } int go() { int x[2] = {}, y[3] = {}; printf("%d\n", arr(x, y));  return 0; }
}
namespace n14 {
template <class T, unsigned long... Ns> int arr2(T (&...a)[Ns]) { return (int)(Ns * ... * 1); } int go() { int x[2] = {}, y[3] = {}; printf("%d %d\n", arr2(x, y), arr2(y));  return 0; }
}
namespace n15 {
template <unsigned long... Ns> int arr(const int (&...a)[Ns]) { return (int)(Ns + ... + 0) + (a[0] + ... + 0); } int go() { int x[2] = {1}, y[3] = {5}; printf("%d %d\n", arr(x, y), arr(y));  return 0; }
}
namespace n16 {
template <class T, unsigned long... Ns> int arr2(T (&...a)[Ns]) { return (int)(Ns * ... * 1); } int go() { int x[2] = {}, y[3] = {}; printf("%d %d\n", arr2(x, y), arr2(y));  return 0; }
}
namespace n17 {
template <unsigned long... Ns> int lens(const char (&&...a)[Ns]) { return (int)(Ns + ... + 0); } template <unsigned long... Ns> int slens(const char (&...a)[Ns]) { return (int)(Ns + ... + 0); } int go() { printf("%d\n", slens("ab", "cde"));  return 0; }
}
int main() {
  printf("1: "); printf("= %d\n", n1::go());
  printf("2: "); printf("= %d\n", n2::go());
  printf("3: "); printf("= %d\n", n3::go());
  printf("4: "); printf("= %d\n", n4::go());
  printf("5: "); printf("= %d\n", n5::go());
  printf("6: "); printf("= %d\n", n6::go());
  printf("7: "); printf("= %d\n", n7::go());
  printf("8: "); printf("= %d\n", n8::go());
  printf("9: "); printf("= %d\n", n9::go());
  printf("10: "); printf("= %d\n", n10::go());
  printf("11: "); printf("= %d\n", n11::go());
  printf("12: "); printf("= %d\n", n12::go());
  printf("13: "); printf("= %d\n", n13::go());
  printf("14: "); printf("= %d\n", n14::go());
  printf("15: "); printf("= %d\n", n15::go());
  printf("16: "); printf("= %d\n", n16::go());
  printf("17: "); printf("= %d\n", n17::go());
  return 0;
}
