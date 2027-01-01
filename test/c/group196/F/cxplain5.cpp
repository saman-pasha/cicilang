#define TWO(N) constexpr int N(int x) { return x + 1; } int N(long x) { return (int)x + 2; }
TWO(f)
constexpr int a = f(3); static_assert(f(1) == 2);
constexpr int b = f(3L);
