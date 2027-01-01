// a use of a constant after a product of it in parentheses, which is no declaration
constexpr int a = 2, b = 3; const int c = 4, d = 5; constexpr int f(int x) { return x; } struct S { static constexpr int k = 2, m = 3; static_assert((k * m) == 6); static_assert(m == 3); int z[m]; };
static_assert((a * b) == 6, "m"); static_assert(b == 3, "m"); static_assert(f(c * d) == 20, "m"); static_assert(d == 5, "m"); int x[b], y[d]; enum { E = (a * d), F = d }; int w[(a & b) + 1]; int v[b];
int main() { constexpr int p = 2, q = 7; static_assert((p * q) == 14); static_assert(q == 7); int u[f(p * q)]; switch (a) { case (p & q): break; case q: break; } return 0; }
