// 1.6.214: a friend template's deduced result, its body's own aliases and locals first
extern "C" int printf(const char *, ...);
template <long N> struct Ra { static constexpr long num = N; };
template <class P> struct Q { long v; constexpr explicit Q(long x) : v(x) {} static constexpr long bias() { return P::num; }
  template <class P2> friend constexpr auto g(Q a, Q<P2> b) { using R = Ra<P2::num + 1>; return b.v ? Q<R>(b.v + a.v) : Q<R>(0); }
  template <class P2> friend constexpr auto h(Q a, Q<P2> b) -> Q<Ra<P2::num + 2>> { using R = Ra<P2::num + 2>; return b.v ? Q<R>(b.v * a.v) : Q<R>(0); }
  template <class P2> friend constexpr auto k(Q a, Q<P2> b) { using R = Ra<P2::num * 3>; Q<R> q(b.v - a.v); return q; }
  template <class P2> friend decltype(auto) m(Q a, Q<P2> b) { using R = Ra<P2::num * 4>; Q<R> q(b.v + a.v + bias()); return q; } };
template <class P> void show(Q<P> q) { printf("%ld %ld\n", q.v, P::num); }
int main() { Q<Ra<5>> a(2); Q<Ra<7>> b(9); show(g(a, b)); show(h(a, b)); show(k(a, b)); show(m(a, b)); }
