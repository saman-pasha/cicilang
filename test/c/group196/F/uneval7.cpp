#include <cstdio>
#include <typeinfo>
#include <utility>
int c = 0, d = 0;
struct B { int k; B(int k = 0) : k(k) { ++c; } B(const B &o) : k(o.k) { ++c; } virtual ~B() { ++d; } };
struct D : B { D() : B(5) {} };
B mkb() { return B(1); }
B &rb() { static D x; return x; }
B *pb() { static D x; return &x; }
B &&xb() { static D x; return static_cast<B &&>(x); }
struct S { int k; S(int k) : k(k) { ++c; } ~S() { ++d; } };
S mks(S s) { return S(s.k); }
int main() {
  const char *a = typeid(mkb()).name(); std::printf("%s %d %d\n", a, c, d);
  a = typeid(rb()).name(); std::printf("%s %d %d\n", a, c, d);
  a = typeid(*pb()).name(); std::printf("%s %d %d\n", a, c, d);
  a = typeid(xb()).name(); std::printf("%s %d %d\n", a, c, d);
  a = typeid(mks(S(3))).name(); std::printf("%s %d %d\n", a, c, d);
  a = typeid(D()).name(); std::printf("%s %d %d\n", a, c, d);
  D o; B &r = o; a = typeid(r).name(); std::printf("%s %d %d\n", a, c, d);
  a = typeid((rb(), 3)).name(); std::printf("%s %d %d\n", a, c, d);
  try { B *n = nullptr; a = typeid(*n).name(); } catch (const std::bad_typeid &e) { std::printf("bad\n"); }
  while (sizeof(mks(S(1))) == 4 && c < 9) { S t(1); }
  std::printf("%d %d\n", c, d);
  return 0;
}
