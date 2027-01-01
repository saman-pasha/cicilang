// what the specifier rules of 1.6.77 keep in C++: a virtual function overridden down two classes, a pure one declared again
// pure, const and static members, an explicit constructor and conversion, a final class and a final function that nothing
// derives or overrides, a mutable member that is not const, a constructor and a destructor that return nothing, an override
// of one of a base's overloaded virtuals
#include <cstdio>
struct B { virtual int f() const { return 1; } virtual int g() const = 0; virtual ~B() {} };
struct D : B { int f() const override { return 2; } int g() const override = 0; };
struct E final : D { int f() const final { return 3; } int g() const override { return 4; } };
struct S {
  int v;
  mutable int hits = 0;
  explicit S(int x) : v(x) { if (x < 0) return; }
  ~S() { return; }
  int get() const { hits++; return v; }
  static int twice(int a) { return a * 2; }
  explicit operator bool() const { return v != 0; }
};
struct V { virtual int h(int) { return 10; } virtual int h(double) { return 20; } virtual ~V() {} };
struct W : V { int h(double) override { return 30; } };
int main() {
  E e;
  const B &b = e;
  S s(5);
  int got = s.get() + s.get();
  W w;
  V &v = w;
  std::printf("%d %d %d %d %d %d %d %d\n", b.f(), b.g(), got, s.hits, S::twice(4), (bool)s ? 1 : 0, v.h(1), v.h(1.0));
  return 0;
}
