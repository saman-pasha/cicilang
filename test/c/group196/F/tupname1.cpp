namespace std { using size_t = decltype(sizeof(0)); template <class T> struct tuple_size; template <size_t I, class T> struct tuple_element; }
struct P { int x; long y; template <std::size_t I> auto &get() { if constexpr (I == 0) return x; else return y; } template <std::size_t I> auto &get() const { if constexpr (I == 0) return x; else return y; } };
template <> struct std::tuple_size<P> { static constexpr std::size_t value = 2; };
template <> struct std::tuple_size<const P> { static constexpr std::size_t value = 2; };
template <> struct std::tuple_element<0, P> { using type = int; };
template <> struct std::tuple_element<1, P> { using type = long; };
template <> struct std::tuple_element<0, const P> { using type = const int; };
template <> struct std::tuple_element<1, const P> { using type = const long; };
int f(P p) {
  auto &[a, b] = p;
  int *q = a;
  q = b;
  const auto &[c, d] = p;
  c = 1;
  int &r = c;
  long *s = d;
  { int a = 1; q = a; }
  return b;
}
int *g(P p) {
  auto [e, h] = p;
  return e;
}
