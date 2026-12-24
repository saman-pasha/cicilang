#include <cstdio>
struct F { int operator()() { return 1; } int operator()() const { return 2; } int m() { return 3; } int m() const { return 4; } int operator[](int) { return 5; } int operator[](int) const { return 6; } };
struct Q { F f; F a[2]; F b[2][2]; int k = 3; int ow() { return 7; } int ow() const { return 8; }
  int l1() const { auto g = [this] { return f() * 1000 + f.m() * 100 + f[0] * 10 + ow(); }; return g(); }
  int l2() { auto g = [this] { return f() * 1000 + f.m() * 100 + f[0] * 10 + ow(); }; return g(); }
  int l3() const { auto g = [&] { return this->f() * 1000 + this->f.m() * 100 + this->ow() * 10 + a[1].m(); }; return g(); }
  int l4() const { auto g = [=] { return a[0]() * 1000 + b[1][0]() * 100 + b[0][1].m() * 10 + a[1](); }; return g(); }
  int l5() { auto g = [*this] { return f() * 100 + f.m() * 10 + ow(); }; return g(); }
  int l6() { auto g = [*this]() mutable { return f() * 100 + f.m() * 10 + ow(); }; return g(); }
  int l7() const { auto g = [this] { return [this] { return f() * 10 + ow(); }(); }; return g(); }
  int e() const { return a[1]() * 1000 + a[0].m() * 100 + b[1][1].m() * 10 + b[0][0](); }
  int e2() { return a[1]() * 1000 + a[0].m() * 100 + b[1][1].m() * 10 + b[0][0](); } };
struct PS { F f[2]; };
int main() { F x; Q q{}; const Q c = q;
  std::printf("%d %d %d %d %d %d %d\n", q.l1(), q.l2(), q.l3(), q.l4(), q.l5(), q.l6(), q.l7()); std::printf("%d %d %d %d %d\n", c.l1(), c.l3(), c.l4(), c.e(), q.e2());
  const PS ps{}; PS pt{}; std::printf("%d %d %d %d\n", ps.f[1](), ps.f[0].m(), pt.f[1](), pt.f[0].m()); const F fa[2]{}; F fb[2]; std::printf("%d %d %d %d\n", fa[1](), fa[0].m(), fb[1](), fb[0].m()); return 0; }
