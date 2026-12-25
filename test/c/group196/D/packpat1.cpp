// an expansion of a pattern as the last argument of a template-id: each pack takes its element of every match
extern "C" int printf(const char *, ...);
template <class... T> struct V { static const int n = sizeof...(T); }; template <class T, class U> struct D { T t; U u; }; template <class T> struct A { T t; }; template <int N> struct I {}; template <class T, int N> struct E {};
template <class... T> int f(V<D<T, int>...>) { return sizeof...(T); } template <class... T, class... U> int g(V<D<T, U>...>) { return (sizeof(T) + ... + 0) * 100 + (sizeof(U) + ... + 0); }
template <int... N> int h(V<I<N>...>) { return (N + ... + 0); } template <class F, class... T> int k(V<F, A<T>...>) { return sizeof(F) * 100 + (sizeof(T) + ... + 0); }
template <class... T> int p(V<T *...>) { return (sizeof(T) + ... + 0); } template <class... T, int... N> int q(V<E<T, N>...>) { return ((sizeof(T) * N) + ... + 0); }
template <class... T> int r(V<const T &...>) { return (sizeof(T) + ... + 0); } template <class X> int s(X) { return -1; } template <class... T> int s(V<A<T>...>) { return sizeof...(T); }
template <class... T> struct S { static const int k = 0; }; template <class... T> struct S<A<T>...> { static const int k = 1 + sizeof...(T); }; template <class... T, class... U> struct S<D<T, U>...> { static const int k = 10 + sizeof...(U); };
int main() { printf("%d %d %d\n", f(V<D<char, int>, D<long, int>>()), f(V<>()), g(V<D<char, int>, D<long, short>>())); printf("%d %d %d\n", h(V<I<3>, I<4>>()), k(V<char, A<int>, A<double>>()), k(V<long>()));
  printf("%d %d %d\n", p(V<int *, char *>()), q(V<E<int, 2>, E<char, 5>>()), r(V<const int &, const short &>())); printf("%d %d %d\n", s(V<A<int>, A<char>>()), s(V<int>()), s(V<A<int>, int>()));
  printf("%d %d %d %d\n", S<A<int>, A<char>>::k, S<int>::k, S<D<int, char>>::k, S<A<int>, D<int, int>>::k); return 0; }
