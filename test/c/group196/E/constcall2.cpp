constexpr int g(int n) { int x = n; x += 3; return x; }
constexpr int a1 = g(1), a2 = g(2); static_assert(a2 == 5);
constexpr int b1 = g(1); constexpr int b2 = b1 + 1, b3 = b2 + g(b1); static_assert(b3 == 12);
constexpr int c1 = g(1), c2 = 7; static_assert(c2 == 7 && c1 == 4);
namespace n { constexpr int d1 = g(1), d2 = g(d1); static_assert(d2 == 7); }
struct S { static constexpr int e1 = 4, e2 = e1 + 1; }; static_assert(S::e2 == 5);
int main() { constexpr int f1 = g(1), f2 = g(f1); static_assert(f2 == 7); int q[f2]; return sizeof q; }
