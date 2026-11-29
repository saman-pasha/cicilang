// classdecls.cpp (1.6.69): named classes defined in their objects' declarations at file scope -- a call operator, a const
// member, two objects, a static one with braces, one in a namespace, one in the program's own header, one with a constructor
// and a destructor, one with a base, one with a static member and one behind a pointer and an array -- each built and run as
// clang++'s: their members were `not lowered yet: no_member(...)' and a call operator `class(...)'
#include <cstdio>
#include "classdecls_h.h"
struct Fo { int operator()(int x) const { return x + 1; } } fo;
struct Gm { int m = 3; int get() const { return m; } } gm, gm2;
static struct Hs { int v; int twice() { return v * 2; } } hs = {21};
namespace ns { struct In { int n = 5; int plus(int a) const { return n + a; } } in; }
struct Ct { int v; Ct() : v(7) { std::puts("ctor"); } ~Ct() { std::puts("dtor"); } int get() const { return v; } } ct;
struct Base { int b = 10; int base() const { return b; } };
struct Der : Base { int d = 1; int sum() const { return base() + d; } } der;
struct St { static int count; static int next() { return ++count; } int id = next(); } st1, st2;
int St::count = 0;
struct Pt { int x, y; int area() const { return x * y; } } pts[2] = {{2, 3}, {4, 5}}, *pp = &pts[1];
int main() {
  std::printf("%d %d %d %d %d %d\n", fo(1), gm.get(), gm2.get() + 1, hs.twice(), ns::in.plus(2), hd.doubled());
  std::printf("%d %d %d %d %d %d\n", ct.get(), der.sum(), st1.id, st2.id, pts[0].area(), pp->area());
  return 0;
}
