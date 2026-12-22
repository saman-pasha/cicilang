// FLAGS: -w
extern "C" int printf(const char *, ...);
constexpr long double k = 1.5L; static_assert(k * 2 == 3.0L); static_assert(k > 1.0L); static_assert(-k < 0); static_assert(!(k == 1.25L));
constexpr long double sq(long double x) { return x * x; } static_assert(sq(3.0L) == 9.0L); static_assert(sq(2) == 4);
static_assert(0.1L + 0.2L != 0.3); static_assert((double)0.1L == 0.1); static_assert(0.1L != 0.1); static_assert(1.0L / 3.0L != 1.0 / 3.0); static_assert((float)0.1L == 0.1f);
constexpr long double sum(int n) { long double s = 0; for (int i = 1; i <= n; i++) s += i / 2.0L; return s; } static_assert(sum(4) == 5.0L); static_assert((int)sum(5) == 7);
struct P { long double x; int y; constexpr P(long double a) : x(a), y((int)(a * 2)) {} constexpr long double g() const { return x + y; } }; constexpr P p(2.25L); static_assert(p.g() == 6.25L); static_assert(p.y == 4);
namespace n { constexpr long double k = 9007199254740993.0L; static_assert(k != 9007199254740992.0L); static_assert((long)k == 9007199254740993); constexpr double d = 2.5L; static_assert(d == 2.5); }
constexpr float fl = 2.5f; static_assert(fl * 2.0L == 5); static_assert(k ? true : false); constexpr bool b = k; static_assert(b);
constexpr long double wi = 9007199254740993; static_assert(wi == 9007199254740993.0L); static_assert(1 + 9007199254740992.0L == wi); static_assert(wi * 2 - 18014398509481985LL == 1.0L); constexpr long double wp(long long a) { long double r = a; r += 1LL; return r; } static_assert(wp(9007199254740992) == wi);
template <int N> struct T { static constexpr int v = N; };
int f(int k) { return T<(int)(::k * 4)>::v + k; }
int main() { constexpr int m = (int)(k * 4); int a[m]; constexpr long double l = 1.0L / 3.0L; long double z = l * 3; constexpr double c = sq(1.5L); printf("%d %d %.20Lf %.20Lf %g %.3Lf\n", (int)(sizeof a / sizeof *a), f(1), l, z, c, sum(3)); { constexpr int k = 7; static_assert(k == 7); } }
