struct Q { long v; constexpr explicit Q(long a) : v(a) {} constexpr Q neg() const { return Q(-v); } constexpr Q &add(long k) { v += k; return *this; } }; constexpr Q f(long v) { return Q(v); } constexpr int g(int k) { return k; }
constexpr long j = (g(1), f(2)).v; static_assert(j == 2); static_assert((g(1), f(3)).add(4).v == 7);
