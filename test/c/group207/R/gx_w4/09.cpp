constexpr double f(double d) { return d * 2; }
constexpr int k = f(3.3); constexpr double tau = 6.28; constexpr int t = tau; constexpr long l = -2.5; constexpr unsigned char u = 2.9f; constexpr int m = -f(1.3);
static_assert(k == 6 && t == 6 && l == -2 && u == 2 && m == -2);
