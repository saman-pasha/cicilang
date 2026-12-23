extern "C" int printf(const char *, ...);
union U { int i; float f; }; constexpr U u{3}, w{.f = 1.5f}; constexpr int ui = u.i; static_assert(ui == 3 && w.f == 1.5f); U gu{.f = 2.5f}; U gi = {.i = 4}; struct H { int k; U u; } h{1, {.f = 3.5f}};
struct P { int x, y; constexpr int g() const { return x; } }; constexpr int P::*mp = &P::y; constexpr P pp{4, 5}; constexpr int mv = pp.*mp; static_assert(mv == 5); constexpr int (P::*mf)() const = &P::g; static_assert((pp.*mf)() == 4);
constexpr int f(int x) { return x + 1; } constexpr int (*fp)(int) = f; static_assert(fp(2) == 3); constexpr int ap(int (*g)(int), int x) { return g(x); } static_assert(ap([](int k) { return k * 2; }, 3) == 6);
int main() { printf("%d %g %g %d %g\n", u.i, w.f, gu.f, gi.i, h.u.f); printf("%d %d %d\n", pp.*mp, (pp.*mf)(), fp(4)); return 0; }
