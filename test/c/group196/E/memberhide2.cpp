struct A { int h(int) const { return 3; } int g(int) { return 1; } int q(int) const { return 3; } int p(int) { return 1; } }; struct D : A { int h(int) { return 30; }
  int g(const char *) { return 2; } };
struct V { virtual int h(int) const { return 3; } }; struct W : V { int h(int) { return 30; } };
struct E : A { int q(int) { return 1; }
  int j() const { return q(1); }
  int k() const { return p(1); } };
int main() { const D c{}; D d;
  int a = c.h(1);
  const W w{};
  int b = w.h(1);
  const W *p = &w;
  b += p->h(2);
  a += d.g(1);
  return a + b; }
