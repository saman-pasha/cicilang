extern "C" int printf(const char *, ...);
struct P { int x, y; constexpr P(int a = 7, int b = 8) : x(b), y(a) {} constexpr int sum() const { return x + y; } };
constexpr P ps[5] = {{1, 2}, P(3, 4), 5}; static_assert(ps[0].x == 2 && ps[1].x == 4 && ps[2].y == 5 && ps[4].x == 8);
const P qs[2] = {{1, 2}}; P rs[2] = {{1, 2}};
struct D { int k; constexpr D(int k) : k(k) {} ~D() { printf("~%d ", k); } }; const D ds[2] = {1, 2};
namespace n { constexpr P ts[] = {{1, 2}, {3, 4}}; constexpr int f() { int s = 0; for (const P &p : ts) s = s * 10 + p.x; return s; } }
template <int N> struct I { static constexpr int v = N; };
int main() { rs[1].x++; int s = 0; for (auto &p : ps) s += p.sum(); printf("%d %d %d %d %d\n", s, qs[1].x, rs[1].x, n::f(), I<ps[1].x + n::f()>::v); const P *p = ps + 1; printf("%d %d\n", p->x, (int)(sizeof ps / sizeof ps[0])); switch (24) { case n::f(): printf("ok\n"); } }
