template <unsigned long N> struct tag : tag<N - 1> {};
template <> struct tag<0> {};
struct fn {
  template <class T> static constexpr auto go(T &&t, tag<2>) -> decltype(t.foo()) { return 2; }
  template <class T> static constexpr auto go(T &&t, tag<1>) -> decltype(t + 1) { return t + 1; }
  template <class T> static constexpr auto go(T &&t, tag<0>) -> decltype(0) { return 0; }
  template <class T> constexpr auto operator()(T &&t) const -> decltype(go(t, tag<2>())) { return go(t, tag<2>()); }
};
struct E {};
int main() { E e; return fn{}(3) + 10 * fn{}(e); }
