// floating values that their type holds and pointers to an array's end, in constants (1.6.214)
#include <limits>
#include <cstdint>
constexpr int64_t big = static_cast<int64_t>(9.0e18);
constexpr uint8_t u = static_cast<uint8_t>(255.9);
constexpr int neg = static_cast<int>(-2147483648.9);
constexpr unsigned un = static_cast<unsigned>(-0.9);
constexpr long lm = static_cast<long>(-9223372036854775808.0);
constexpr bool b = static_cast<bool>(1e30);
constexpr int ar[4] = {1, 2, 3, 4};
constexpr const int *e = ar + 4;
constexpr const int *f = e - 4;
constexpr int sum(const int *a, const int *z) { int s = 0; for (; a != z; ++a) s += *a; return s; }
static_assert(sum(ar, ar + 4) == 10);
static_assert(sum(ar + 1, &ar[3]) == 5);
constexpr int rsum(const int *a, int n) { int s = 0; for (const int *p = a + n; p != a; ) { --p; s = s * 10 + *p; } return s; }
static_assert(rsum(ar, 4) == 4321);
struct P { int x[3]; int y; };
constexpr P ps[2] = {{{1, 2, 3}, 4}, {{5, 6, 7}, 8}};
constexpr const int *g = ps[1].x + 3;
constexpr const P *h = ps + 2;
constexpr const char *s = "abc" + 4;
constexpr int one = 7;
constexpr const int *o = &one + 1;
constexpr int len(const char *p) { const char *q = p; while (*q) ++q; return q - p; }
static_assert(len("hello") == 5);
constexpr float flt = static_cast<float>(1.5);
constexpr int from_max = static_cast<int>(static_cast<double>(std::numeric_limits<int>::max()));
extern "C" int printf(const char *, ...);
int main() { printf("%ld %d %d %u %ld %d %d %d\n", (long) big, u, neg, un, lm, b, from_max, (int) (e - f)); return 0; }
