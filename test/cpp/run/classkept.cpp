// What the rule of a class for a parameter of another class keeps (1.6.60): a derived class for its base, a conversion
// function, the class itself through a typedef and a const, a base's conversion function, a class's converting
// constructor, a library class's conversion, and the overload that fits
#include <cstdio>
#include <functional>
struct S { int a; };
struct D : S { int extra; };
struct DD : D { };
struct T { int b; operator S() const { return S{b * 2}; } };
struct TB : T { };
typedef S SA;
union U { int i; float f; };
static int f(S s) { return s.a; }
static int fr(const S &s) { return s.a + 1; }
static int fu(U u) { return u.i; }
static int g(S s) { return s.a; }
static int g(T t) { return t.b + 100; }
struct M { int m(S s) { return s.a + 10; } int r(const S &s) { return s.a + 20; } };
struct K { int v; K(S s) : v(s.a * 3) {} };
struct W { int v; W(const T &t) : v(t.b + 1000) {} };
static int fw(W w) { return w.v; }
int main() {
  D d;
  d.a = 4;
  d.extra = 0;
  DD dd;
  dd.a = 5;
  T t{6};
  TB tb;
  tb.b = 7;
  const SA ca{8};
  U u{9};
  M o;
  std::printf("%d %d %d %d %d %d\n", f(d), f(dd), f(t), f(tb), f(ca), fr(d));
  std::printf("%d %d %d %d\n", fu(u), g(t), g(S{3}), o.m(d) + o.r(t));
  K k1(d);
  K k2(t);
  K k3 = K(dd);
  std::printf("%d %d %d\n", k1.v, k2.v, k3.v);
  S s9{9};
  std::printf("%d %d\n", fw(t), f(std::ref(s9)));
  return 0;
}
