#include <cstdio>
int f(int); int g(int, double) noexcept; void v(); typedef int FT(int);
template <class T> struct Q { static const int v = 1; }; template <class R, class A> struct Q<R(A)> { static const int v = 7; }; template <class R> struct Q<R()> { static const int v = 8; };
template <class R, class A, class B> struct Q<R(A, B)> { static const int v = 6; };
template <class T> struct P { static const int v = 1; }; template <class R, class... A> struct P<R(A...)> { static const int v = 10 + sizeof...(A); };
template <class T> struct I { static const int v = 0; }; template <> struct I<int(int)> { static const int v = 5; };
int main() {
  printf("%d %d %d %d\n", Q<int(int)>::v, Q<decltype(f)>::v, Q<FT>::v, Q<decltype(v)>::v);
  printf("%d %d %d %d\n", P<int(int)>::v, P<decltype(f)>::v, P<FT>::v, P<decltype(v)>::v);
  printf("%d %d %d\n", I<int(int)>::v, I<decltype(f)>::v, I<FT>::v);
  Q<decltype(f)> q; printf("%d\n", q.v);
  using X = Q<decltype(f)>; printf("%d\n", X::v); return 0;
}
