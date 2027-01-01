#include <utility>
#include <cstdio>
struct M { int v; M(int k) : v(k) {} M(const M &o) : v(o.v) { std::printf("c "); } M(M &&o) : v(o.v) { o.v = 0; std::printf("m "); } M &operator=(M &&o) { v = o.v; o.v = -1; return *this; } }; struct P { M m; int r() && { return m.v; } int l() & { return m.v + 1; } int c() const & { return m.v + 2; } };
int ty(M &) { return 1; } int ty(M &&) { return 2; } int ty(const M &) { return 3; }
int main() { P p{5}; const P cp{7}; M P::*q = &P::m; int (P::*r)() && = &P::r; int (P::*l)() & = &P::l; int (P::*c)() const & = &P::c; std::printf("%d %d %d %d\n", (std::move(p).*r)(), (p.*l)(), (p.*c)(), (P{9}.*r)()); std::printf("%d %d %d %d\n", ty(p.*q), ty(std::move(p).*q), ty(cp.*q), ty((&p)->*q));
  M a = std::move(p).*q; std::printf("%d %d\n", a.v, p.m.v); M b = p.*q; (p.*q) = M(4); std::printf("%d %d\n", b.v, p.m.v); M d = std::move(p.*q); std::printf("%d %d\n", d.v, (static_cast<P &&>(p).*r)()); M &&x = std::move(p).*q; x.v = 8; std::printf("%d\n", p.m.v); return 0; }
