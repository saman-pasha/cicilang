#include <utility>
#include <cstdio>
struct T { int v; T(int v = 0) : v(v) {} T(const T &o) : v(o.v) {} T(T &&o) noexcept : v(o.v) { o.v = -1; } ~T() {} };
struct P { int v; };
int main() { T t0(3); P p{4}; int i = 5; { auto &&r10 = std::move(t0); std::printf("%d\n", r10.v); } { T &&r = std::move(t0); r.v = 9; } { const auto &r = std::move(t0); std::printf("%d\n", r.v); } { auto &&r = std::move(p); r.v++; auto &&q = std::move(i); q++; const T &c = std::move(t0); std::printf("%d %d %d\n", p.v, i, c.v); } { auto &&r = std::move(p.v); r++; } std::printf("%d\n", p.v); }
struct U { T a; T b; }; T gg(8); auto &&gr = std::move(gg); T fr(T &&x) { auto &&y = std::move(x); const auto &z = std::move(y); return T(z.v + y.v); }
struct Pr { Pr() { U u{T(1), T(2)}; auto &&m = std::move(u.a); auto &&w = std::move(u).b; m.v = 5; w.v = 6; T c = std::move(m); static auto &&sr = std::move(gg); std::printf("%d %d %d %d %d %d\n", u.a.v, u.b.v, c.v, gr.v, sr.v, fr(T(4)).v); } } pr;
