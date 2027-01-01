constexpr double sum(int n) { double s = 0; for (int i = 1; i <= n; i++) s += i / 2.0; return s; }
static_assert(sum(4) == 5.0); static_assert((int)sum(5) == 7); static_assert(static_cast<int>(sum(5) * 2) == 15); static_assert((int)(1.0 - sum(3)) == -2); static_assert((bool)sum(1)); static_assert((unsigned char)sum(3) == 3);
constexpr double k = 1.5; template <int N> struct T { static constexpr int v = N; }; static_assert(T<(int)(k * 4)>::v == 6); static_assert(T<(int)sum(2)>::v == 1); struct P { double x; int y; constexpr P(double a) : x(a), y((int)(a * 2)) {} }; constexpr P p(2.25); static_assert(p.y == 4);
int main() { int a[(int)sum(5)]; return sizeof(a) / sizeof(*a); }
