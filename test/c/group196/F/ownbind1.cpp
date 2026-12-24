#include <cstdio>
#include <utility>
#include <tuple>
struct T { int a; long b; template <unsigned long I> auto get() const { if constexpr (I == 0) return a; else return b; } };
template <> struct std::tuple_size<T> { static constexpr unsigned long value = 2; };
template <> struct std::tuple_element<0, T> { using type = int; };
template <> struct std::tuple_element<1, T> { using type = long; };
struct N { int n; explicit N(int x) : n(x) { printf("+%d ", n); } N(const N &o) : n(o.n) { printf("c%d ", n); } ~N() { printf("-%d ", n); } };
namespace q {
  struct U { int v[3]; };
  template <std::size_t I> int &get(U &u) { return u.v[I]; }
  template <std::size_t I> const int &get(const U &u) { return u.v[I]; }
  template <std::size_t I> int &&get(U &&u) { return static_cast<int &&>(u.v[I]); }
  struct M { int k; };
  template <std::size_t I> N get(const M &m) { return N(m.k + I); }
}
template <> struct std::tuple_size<q::U> : std::integral_constant<std::size_t, 3> {};
template <std::size_t I> struct std::tuple_element<I, q::U> { using type = int; };
template <> struct std::tuple_size<q::M> : std::integral_constant<std::size_t, 2> {};
template <std::size_t I> struct std::tuple_element<I, q::M> { using type = N; };
struct B : T { int c = 9; };
template <> struct std::tuple_size<B> { static constexpr unsigned long value = 2; };
template <std::size_t I> struct std::tuple_element<I, B> : std::tuple_element<I, T> {};
int main() {
  auto [x, y] = T{1, 2};
  x++; printf("%d %ld %d %d\n", x, y, (int)sizeof(x), (int)sizeof(y));
  const auto [cx, cy] = T{3, 4}; printf("%d %ld\n", cx, cy);
  q::U u{{5, 6, 7}};
  auto &[a, b, c] = u; b = 60; printf("%d %d %d %d\n", a, b, c, u.v[1]);
  auto [d, e, f] = u; e = 1; printf("%d %d %d\n", d, e, u.v[1]);
  const auto &[g, h, i] = u; printf("%d %d %d %d\n", g, h, i, &h == &u.v[1]);
  { auto [m, n] = q::M{10}; printf("[%d %d] ", m.n, n.n); } printf("\n");
  B bb; bb.a = 11; bb.b = 12; auto [ba, bl] = bb; printf("%d %ld\n", ba, bl);
  T ts[2] = {{1, 2}, {3, 4}}; for (auto [p, r] : ts) printf("%d %ld ", p, r); printf("\n");
  std::pair<int, long> pr{1, 2}; auto &[p1, p2] = pr; p2 = 5; std::tuple<int, N> tp{3, N(4)}; auto &[t1, t2] = tp; printf("%ld %d %d\n", pr.second, t1, t2.n);
}
