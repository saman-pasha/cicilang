struct Q { long v; constexpr explicit Q(long a) : v(a) {} constexpr Q neg() const { return Q(-v); } constexpr Q &add(long k) { v += k; return *this; } }; constexpr Q f(long v) { return Q(v); } constexpr int g(int k) { return k; }
constexpr Q h = (f(1), f(2)).neg(); static_assert(h.v == -2);
