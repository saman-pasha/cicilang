#include <array>
#include <bit>
#include <cmath>
#include <cstdint>
#include <limits>
constexpr bool fq(double x) { return x > 1e30; } static_assert(fq(std::numeric_limits<double>::infinity())); constexpr double lo(const double *p, int n) { double m = std::numeric_limits<double>::infinity(); for (int i = 0; i < n; i++) if (p[i] < m) m = p[i]; return m; } constexpr double a[] = { 3, 1, 2 }; static_assert(lo(a, 3) == 1);
constexpr double k = std::numeric_limits<double>::quiet_NaN(); static_assert(k != k); static_assert(__builtin_isnan(k)); constexpr bool nn(double d) { return __builtin_isnan(d); } static_assert(nn(k) && !nn(1.0));
static_assert(std::bit_cast<unsigned>(1.5f)==0x3fc00000);
static_assert(std::bit_cast<float>(0x3fc00000u)==1.5f);
static_assert(std::bit_cast<std::uint64_t>(-2.5)==0xc004000000000000ull);
static_assert(std::bit_cast<double>(0xc004000000000000ull)==-2.5);
static_assert(std::bit_cast<std::uint64_t>(0.1)==0x3fb999999999999aull);
static_assert(std::bit_cast<double>(0x3fb999999999999aull)==0.1);
static_assert(std::bit_cast<int>(-1.0f)==(int)0xbf800000);
static_assert(std::bit_cast<std::uint32_t>(1e-45f)==1);
static_assert(std::bit_cast<std::uint64_t>(5e-324)==1);
static_assert(std::bit_cast<double>((std::uint64_t)1)==5e-324);
static_assert(std::bit_cast<std::uint32_t>(-0.0f)==0x80000000u);
static_assert(std::bit_cast<std::uint32_t>(__builtin_inff())==0x7f800000u);
static_assert(std::bit_cast<float>(0x7f800000u)==__builtin_inff());
static_assert(std::bit_cast<unsigned>(-1)==0xffffffffu);
static_assert(std::bit_cast<int>(0xffffffffu)==-1);
struct P { short a, b; }; constexpr P p = std::bit_cast<P>(0x00020001); static_assert(p.a==1&&p.b==2);
static_assert(std::bit_cast<int>(P{3,4})==0x40003);
constexpr auto ar = std::bit_cast<std::array<unsigned char,4>>(0x01020304); static_assert(ar[0]==4&&ar[3]==1);
enum class E : unsigned char { a = 3 }; static_assert(std::bit_cast<unsigned char>(E::a)==3); static_assert(std::bit_cast<E>((unsigned char)3)==E::a);
constexpr float rsq(float n) { float h = n * 0.5f; int i = std::bit_cast<int>(n); i = 0x5f3759df - (i >> 1); float y = std::bit_cast<float>(i); return y * (1.5f - h * y * y); } static_assert(rsq(4.0f) > 0.499f && rsq(4.0f) < 0.5f);
struct Q { float x; int y; }; constexpr Q q = std::bit_cast<Q>(0x000000073f800000ll); static_assert(q.x == 1.0f && q.y == 7);
constexpr bool sgn(double d) { return std::bit_cast<std::int64_t>(d) < 0; } static_assert(sgn(-0.0) && !sgn(0.0));
int main(){ return std::bit_cast<int>(2.0f) >> 24; }
