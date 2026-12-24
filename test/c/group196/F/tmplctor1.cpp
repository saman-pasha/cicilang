#include <cstdio>
template <class T, class U> constexpr bool conv = __is_convertible(T, U);
struct X { int v; explicit X(int k) : v(k) {} }; struct Y { int v; Y(int k) : v(k) {} };
template <class T> struct Opt { T t; bool c;
  template <class U = T> explicit(!conv<U, T>) Opt(U &&u) : t(static_cast<U &&>(u)), c(false) {}
  template <class U> Opt(const Opt<U> &o) : t(o.t), c(true) {} };
Opt<Y> f(int k) { return k; }
Opt<long> g(int k) { return k; }
struct Hd { Opt<Y> o; Opt<int> p; };
int main() { Opt<X> a(3); Opt<Y> b = 4; Hd h = {5, 6}; Opt<long> c = g(7); printf("%d %d %d %d %ld %d\n", a.t.v, b.t.v, h.o.t.v, h.p.t, c.t, f(8).t.v); }
