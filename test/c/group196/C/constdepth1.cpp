extern "C" int printf(const char *, ...);
constexpr long sum(int n) { return n ? n + sum(n - 1) : 0; } constexpr int len(const char *s) { return *s ? 1 + len(s + 1) : 0; } constexpr double root(double x, double g = 1, int n = 60) { return n == 0 ? g : root(x, (g + x / g) / 2, n - 1); }
constexpr bool odd(int n); constexpr bool even(int n) { return n == 0 ? true : odd(n - 1); } constexpr bool odd(int n) { return n == 0 ? false : even(n - 1); } constexpr int gcd(int a, int b) { if (b == 0) return a; return gcd(b, a % b); } constexpr int fib(int n) { return n < 2 ? n : fib(n - 1) + fib(n - 2); }
struct L { int v; const L *next; constexpr int total() const { return v + (next ? next->total() : 0); } }; constexpr L a{1, nullptr}, b{2, &a}, c{3, &b};
static_assert(sum(400) == 80200 && len("a string of more than thirty-two characters, all of them counted") == 64 && root(25) == 5 && even(100) && gcd(610, 987) == 1 && fib(12) == 144 && c.total() == 6);
int main() { constexpr long k = sum(33); int v[len("12345678901234567890123456789012345")]; printf("%ld %zu %g\n", k, sizeof v / sizeof *v, root(2)); }
