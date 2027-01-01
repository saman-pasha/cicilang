// What the rules of 1.6.157 keep: a base named by a typedef or an alias, its members called and formatted; a class's value
// converted into a record's scalar member, at file scope and in a static local; a static local record of run-time items;
// _Float16 constants; a library instance's pointer beside a pointer of its type; a library class's members that construct
#include <cstdio>
#include <functional>
#include <memory>
#include <string>
#include <vector>
struct B { int n = 5; void print(int x) { printf("B %d\n", x); } };
using BU = B;
typedef BU BT;
struct E : BT { void go() { print(n); println("{}", n); } };
struct X { operator int() const { return 7; } };
struct I { int a, b; };
struct O { I i; int c; };
O g = { X(), 6, 1 };
I gs = { X(), 6 };
int f() { return 7; }
O g2 = { {f(), 6}, 1 };
constexpr _Float16 h = 2;
static_assert(h + h == 4, "h");
constexpr _Float16 q = (_Float16)1.5 * (_Float16)3;
static_assert(q == (_Float16)4.5, "q");
static_assert((double)(_Float16)0.1 == 0.0999755859375, "r");
struct W { std::string s; std::vector<int> v; int k; W() : k(2) {} };
int main() {
  E e; e.go();
  static O s = { X(), 5, 2 };
  static O s2 = { {f(), 5}, 2 };
  O l = { X(), 6, 1 };
  printf("%d %d %d %d\n", g.i.a + g.i.b + g.c, gs.a + gs.b, g2.i.a + g2.c, s.i.a + s.i.b + s.c + s2.i.a + l.i.a);
  long a[4] = {0}; long *qp = a; long *p = a + 3;
  printf("%ld %d\n", (long)(p - std::addressof(a[0])), (int)(std::addressof(a[2]) - qp));
  W w; printf("%d %d %d\n", (int)q, w.k, (int)w.s.size() + (int)w.v.size());
  return 0;
}
