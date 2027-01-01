// ... in C++
constexpr int a = 2, b = 3; enum { K = 4 }; constexpr int f(int x) { return x; } struct Q { int m; }; constexpr Q q{ 3 };
static_assert((a * b) == 7, "m");
static_assert(((K)) == 5);
static_assert((a | b) == 4 && a == 2, "m");
static_assert((a == 3), "m");
static_assert((a == 2) && (b == 2), "m");
static_assert(!(a == 2), "m");
static_assert(f((a + 1)) == (4), "m");
static_assert((int) (a) == 4, "m");
static_assert(((q)).m == 2, "m");
static_assert(-(a) == 2, "m");
static_assert((a ? b : 1) == 1, "m");
static_assert(int(a) == 7);
static_assert(static_cast<int>(a) == 7);
static_assert((a), "ok"); static_assert((a - 2), "z");
