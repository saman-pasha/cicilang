#include <utility>
constexpr bool b = true; const bool cb = false; constexpr int t[2] = {1, 0}; struct S { static constexpr bool k = true; int m; int f() noexcept(k) { return m; } int g() const noexcept(noexcept(m + 1)) { return m; } S &operator=(S &&o) noexcept(noexcept(std::swap(m, o.m))) { m = o.m; return *this; } };
int a() noexcept(b) { return 1; } int c() noexcept(cb) { return 2; } int d() noexcept(t[1]) { return 3; } int e(int x) noexcept(noexcept(x + 1)) { return x; } template <class T> int f(T &x) noexcept(noexcept(x.f())) { return x.f(); } int h(int x, int y) noexcept(sizeof(x) == 4) { return x + y; }
int n = 1;
int main() { S s{4}; auto l = [](int q) noexcept(b) { return q; }; return noexcept(a()) + 2 * noexcept(c()) + 4 * noexcept(d()) + 8 * noexcept(e(1)) + 16 * noexcept(f(s)) + 32 * noexcept(h(1, 2)) + 64 * noexcept(s.g()) + l(3) * 0; }
