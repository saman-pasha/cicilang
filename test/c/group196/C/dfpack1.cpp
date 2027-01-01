extern "C" int printf(const char *, ...);
template <class... T> struct Tup { }; template <class T, class U> struct Pr { }; template <class T, int N> struct Ar { }; template <class T> struct Bx { };
template <class... T> int n(Tup<Tup<T>...>) { return (sizeof(T) + ... + 0); } template <class... T, class... U> int z(Tup<Pr<T, U>...>) { return ((sizeof(T) * sizeof(U)) + ... + 0); }
template <class... T> int p(Tup<T *...>, T... v) { return (sizeof(T) + ... + 0) * 10 + (v + ... + 0); } template <class T, int... N> int a(Tup<Ar<T, N>...>) { return (N + ...) * sizeof(T); } template <class... T> int c(Tup<const T...>) { return (sizeof(T) + ...); }
template <class X> struct K { static constexpr int v = -1; }; template <class... T> struct K<Tup<Bx<T>...>> { static constexpr int v = (sizeof(T) + ... + 0); };
template <class... T, class... U> struct K<Tup<Pr<T, U>...>> { static constexpr int v = 100 + ((sizeof(T) * sizeof(U)) + ...); }; template <class T, class... R> struct K<Pr<T, Tup<R *...>>> { static constexpr int v = 1000 + sizeof...(R); };
template <class R, class... A> struct F; template <class R, class... A> struct F<R(Bx<A>...)> { static constexpr int v = sizeof...(A); using t = Tup<A...>; };
int main() { printf("%d %d %d %d\n", n(Tup<Tup<int>, Tup<char>>{}), z(Tup<Pr<int, char>, Pr<short, long>>{}), p(Tup<int *, char *>{}, 3, 'a'), a(Tup<Ar<short, 3>, Ar<short, 4>>{})); printf("%d %d\n", n(Tup<>{}), c(Tup<const int, const char>{}));
  printf("%d %d %d %d\n", K<Tup<Bx<int>, Bx<char>>>::v, K<Tup<Pr<int, char>, Pr<short, long>>>::v, K<Pr<int, Tup<int *, char *>>>::v, K<Tup<int, Bx<int>>>::v); printf("%d %d\n", F<int(Bx<int>, Bx<char>)>::v, K<int>::v); }
