// 1.6.214: a braced temporary of an aggregate class whose array takes the items, its own braces elided
extern "C" int printf(const char *, ...);
struct V { double e[3]; constexpr const double &operator[](int i) const { return e[i]; } friend constexpr bool operator==(const V &a, const V &b) { for (int i = 0; i < 3; ++i) if (a[i] != b[i]) return false; return true; } };
struct R { int id; int row[2]; int last; int sum() const { return id + row[0] * 10 + row[1] * 100 + last * 1000; } };
constexpr V cross(const V &a, const V &b) { return {a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]}; }
static_assert(cross({1, 0, 0}, {0, 1, 0}) == V{0, 0, 1}); static_assert(cross(V{1, 0, 0}, V{0, 1, 0})[2] == 1); constexpr V kc = V{1, 2, 3};
V g = V{1, 2, 0}; V m[2] = {V{1, 2, 3}, {4, 5, 6}}; double sum(const V &a) { return a[0] + a[1] + a[2]; } V mk(double x) { return V{x, x * 2, 1}; } int by(R r) { return r.sum(); }
int main() { V k = V{1, 2, 0}; k = V{4, 5}; V *p = new V{7, 8, 9}; printf("%g %g %g %g %g %g %g\n", sum(g), sum(m[0]) + sum(m[1]), sum(k), sum(V{1, 1, 1}), sum(mk(2)), sum(*p), sum(kc)); delete p; printf("%d %d %d\n", by(R{1, 2, 3, 4}), by({1, {2, 3}, 4}), R{5, 6}.sum()); }
