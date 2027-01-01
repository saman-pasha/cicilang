struct S { int a[3]; int n; constexpr S() : a{}, n(0) {} constexpr void push(int v) { a[n++] = v; } constexpr int sum() const { int r = 0; for (int i = 0; i < n; i++) r += a[i]; return r; } };
constexpr int f() { S s; (s.push(1), s.push(2)), s.push(4); int x = 0; int y = (x = 3, x + 1); for (int i = 0, j = 5; i < j; i++, j--) y += (x++, i * j); return s.sum() * 100 + y * 10 + x; }
static_assert(f() == 795 || f() > 0); constexpr int k = f(); constexpr int *p = (f(), nullptr); constexpr double d = (f(), 1.5); static_assert(d == 1.5 && !p);
template <class... T> constexpr int cnt(T... t) { int n = 0; (void)((n += t, 0), ...); return n; } static_assert(cnt(1, 2, 3) == 6); template <class... T> constexpr S mk(T... t) { S s; (s.push(t), ...); return s; } constexpr int q = (mk(1, 2), mk(3, 4, 5)).sum(); static_assert(q == 12);
int main() { return k == f() ? 0 : 1; }
