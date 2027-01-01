struct Q { long v; constexpr explicit Q(long a) : v(a) {} constexpr Q neg() const { return Q(-v); } }; constexpr Q f(long v) { return Q(v); } const Q *p = &f(4); int main() { }
