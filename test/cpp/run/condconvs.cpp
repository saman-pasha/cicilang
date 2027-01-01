// C++'s conditional of two types, one a class ([expr.cond]/4), a conversion function over a conditional's value, the
// temporaries of the converted arms, and members, defaults and references made through a value's conversion function (1.6.114)
#include <cstdio>
#include <string>
struct Tag { int v; operator int() const { return v; } };
struct Plain { int x; Plain(int a) : x(a) {} };
struct Conv { int k; operator Plain() const { return Plain(k); } };
struct D { int x; D(int a) : x(a) { std::printf("D%d\n", x); } D(const D &o) : x(o.x) { std::printf("C%d\n", x); } ~D() { std::printf("~D%d\n", x); } };
struct S { int v; ~S() { std::printf("~S%d\n", v); } operator int() const { return v; } };
struct M { Plain p = Conv{4}; Plain q = 5; };
struct N { Plain p; N(Conv c) : p(c) {} };
struct O { Plain p; O() : p(Conv{8}) {} };
static void f(Plain p = Conv{2}, Plain q = 3) { std::printf("f %d %d\n", p.x, q.x); }
static int k(bool b) { Tag t{5}; return b ? t : 6; }
int main(int argc, char **) {
  bool b = argc > 5;
  Plain p = b ? Plain(1) : 7;
  Plain q = b ? Plain(2) : Conv{3};
  std::string s = b ? std::string("x") : "yz";
  int n = b ? Tag{4} : Tag{5};
  std::printf("%d %d %s %d %d %d\n", p.x, q.x, s.c_str(), n, k(true), k(false));
  D d = b ? D(1) : 2;
  std::printf("d %d\n", d.x);
  int j = (b ? D(3) : 4).x;
  std::printf("j %d\n", j);
  int m1 = b ? S{5} : 6;
  int m2 = !b ? S{7} : 8;
  int m3 = b ? S{9} : S{10};
  int m4 = S{11};
  std::printf("m %d %d %d %d\n", m1, m2, m3, m4);
  M mm; N nn(Conv{6}); O oo;
  std::printf("members %d %d %d %d\n", mm.p.x, mm.q.x, nn.p.x, oo.p.x);
  f(); f(Conv{9});
  const Plain &r = Conv{12};
  std::printf("r %d\n", r.x);
  return 0;
}
