struct Q { long v; constexpr explicit Q(long a) : v(a) {} constexpr Q neg() const { return Q(-v); } constexpr Q &add(long k) { v += k; return *this; } }; constexpr Q f(long v) { return Q(v); } constexpr int g(int k) { return k; }
constexpr Q k = (f(1), f(2)); static_assert(k.v == 2); constexpr Q l = ((void)0, Q(3)).neg(); static_assert(l.v == -3);
