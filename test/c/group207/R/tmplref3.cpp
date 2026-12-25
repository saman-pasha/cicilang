// WHAT THOSE REFERENCE PARAMETERS BIND (1.6.219)
#include <cstdio>
#include <type_traits>
#include <string>
struct K { int v; template <class T> K(T &x) : v(x) {} K(const char *) : v(9) {} };
struct Q { int v; template <class T> Q(T &&x) : v(1) {} template <class T> Q(T &x, int y) : v(y) {} };
struct R { int v; template <class T> R(const T &x) : v(2) {} };
struct W { std::string s; template <class... Ts> W(Ts &&...xs) : s(xs...) {} };
template <class... Ts> int v(Ts &...xs) { return sizeof...(xs); } template <class... Ts> int cv(const Ts &...xs) { return sizeof...(xs); } template <class... Ts> int fv(Ts &&...xs) { return sizeof...(xs); }
static_assert(!std::is_constructible_v<K, int>); static_assert(std::is_constructible_v<K, int &>);
int main() { int i = 4; const int c = 5; double d = 1; K k(i); K k2(c); K k3("x"); Q q(3); Q q2(i, 7); R r(3); R r2(i); W w("abc"); W w2(3u, 'x');
  std::printf("%d %d %d %d %d %d %d %s %s %d %d %d %d\n", k.v, k2.v, k3.v, q.v, q2.v, r.v, r2.v, w.s.c_str(), w2.s.c_str(), v(i, c, d), cv(1, i, 2.0), fv(1, i), v()); return 0; }
