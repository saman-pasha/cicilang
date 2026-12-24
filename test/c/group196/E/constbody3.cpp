extern "C" int printf(const char *, ...);
struct R { int &p; constexpr R(int &q) : p(q) { p += 1; } constexpr R(const R &o) : p(o.p) { p += 100; } constexpr ~R() { p *= 2; } constexpr int v() const { return p; } };
constexpr R get(int &q) { return R(q); }
struct Op { int k; constexpr Op operator,(Op o) const { return Op{k * 10 + o.k}; } };
constexpr int f(int n) { int x = n; get(x); (void)get(x); get(x), get(x); n > 2 ? get(x) : R(x); for (get(x); n < 5; get(x), ++n) x += 1; switch (get(x).v()) { default: x += 3; } return x; }
constexpr int g() { Op a{1}, b{2}, c{3}; return (a, b, c).k; }
constexpr int h() { int x = 1; R *p = new R(get(x)); delete p; int y = static_cast<R>(get(x)).v(); return x * 100 + y; }
static_assert(f(3) > 0); constexpr int F = f(3), G = g(), H = h(); static_assert(G == 123);
int main() { int k = 3; printf("%d %d %d %d %d\n", F, f(k), G, H, h()); char a[F % 7 + 1]; printf("%zu\n", sizeof a); }
