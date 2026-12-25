struct P { int a, b; }; struct Q { int a, b; Q(int x, int y) : a(x), b(y) {} };
int f() { int t = 0; for (auto [i, s] = P{0, 1}; i < 3; ++i) t += s; return t; }
int g() { int t = 0; P p{0, 2}; for (auto [i, s] = p; i < 3; ++i) { if (i == 1) continue; t += s; } return t; }
int k() { int t = 0; P p{0, 2}; for (auto &[i, s] = p; i < 3; ++i) t += s; return t + p.a; }
int h() { int t = 0; for (auto [i, s] = Q(0, 1); i < 3; ++i) t += s; return t; }
int l() { if (auto [a, b] = P{1, 2}; a < b) return a + b; switch (auto [c, d] = P{3, 4}; c) { case 3: return d; } return 0; }
int main() { return f() + g() * 10 + k() + h() + l() - 58; }
#include <cstdio>
#include <utility>
constexpr int ce(int n) { int t = 0; for (auto [i, k] = P{0, 2}; i < n; i += k) t += i; return t; } static_assert(ce(5) == 6); template <class T> T tm(T n) { T t = 0; for (auto [i, j] = std::pair<T, T>(0, n); i < j; ++i, --j) t += j - i; return t; }
int extra = printf("%d %d\n", tm(5), ce(7));
