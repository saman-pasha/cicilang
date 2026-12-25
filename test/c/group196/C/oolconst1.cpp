struct O { signed char v; static const O less, same; friend constexpr bool operator<(O a, int) { return a.v < 0; } };
constexpr O O::less{-1}; inline constexpr O O::same{0};
struct V { int a = 0, b = 0; constexpr O cmp(const V &o) const { return a < o.a ? O::less : O::same; } constexpr V plus(V o) const { return V{a + o.a, b + o.b}; } };
static_assert(V{1}.cmp(V{2}).v == -1 && V{1, 2}.cmp(V{1}).v == 0 && V{1}.cmp(V{3}) < 0);
static_assert(V{1}.plus(V{.b = 4}).plus(V{}).b == 4);
struct S { static const int k; static const long m; static const char *const n; static const int t[3]; static const double d; enum { E = 2 }; static const unsigned u; };
const int S::k = 5; constexpr long S::m = 7 * S::k; constexpr const char *S::n = "xy"; constexpr int S::t[3] = {1, S::E, 3}; constexpr double S::d = 2.5; const unsigned S::u = sizeof(S);
static_assert(S::k == 5 && S::m == 35 && S::n[1] == 'y' && S::t[1] == 2 && S::d * 2 == 5);
struct T { int v; constexpr T(int x) : v(x) {} static const T one, two; }; constexpr T T::one(1); constexpr T T::two = 2; static_assert(T::one.v + T::two.v == 3);
namespace n { struct Q { struct R { static const int z; }; }; const int Q::R::z = 9; } char buf[n::Q::R::z]; template <int I> int ti() { return I; }
extern "C" int printf(const char *, ...);
int f(int x) { switch (x) { case S::k: return 1; case n::Q::R::z: return 2; } return 0; }
int main() { constexpr T k = T::two; const int *p = &S::k; int a[S::k]; printf("%d %d %d %zu %d %zu %d %d\n", k.v, *p, S::t[2], sizeof a, ti<S::k>(), sizeof buf, f(5), f(9)); }
