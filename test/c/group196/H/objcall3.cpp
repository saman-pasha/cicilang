#include <cstdio>
struct F { int m() { return 3; } int m() const { return 4; } };
struct Q { F f; int k; mutable int z = 0; int ow() { return 7; } int ow() const { return 8; }
  int l1() const { auto g = [this] { return f.m() * 10 + ow(); }; return g(); }
  int l2() { auto g = [this] { return f.m() * 10 + ow(); }; return g(); }
  int l5() { auto g = [*this] { return f.m() * 10 + ow(); }; return g(); }
  int l6() { auto g = [*this]() mutable { return f.m() * 10 + ow(); }; return g(); }
  int l7() { auto g = [this] { k = 5; return k; }; return g(); }
  int l8() const { auto g = [this] { z = 5; return z; }; return g(); }
  int l9() const { auto g = [this](auto x) { return f.m() * 10 + ow() + x; }; return g(1); }
};
int main() { Q q{}; const Q c{}; std::printf("%d %d %d %d %d %d %d %d\n", q.l1(), q.l2(), q.l5(), q.l6(), q.l7(), q.l8(), c.l1(), c.l9()); return 0; }
