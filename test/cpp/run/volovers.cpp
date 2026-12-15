// volatile overloads of one name (1.6.152; [over.match.funcs]/4): a volatile object calls the volatile one and a plain object
// the plain one, through a pointer too; a volatile method's this points to a volatile object, so its own calls choose the
// volatile overloads; and a member defined out of its class with `volatile' after its parameters is the volatile one
#include <cstdio>
struct A {
  int v;
  int f() { return 1; }
  int f() volatile { return 2; }
  int g() const { return 3; }
  int g() const volatile { return 4; }
  int h() volatile { return f() * 10; }
  int k(int x) { return x; }
  int k(int x) volatile { return x + 100; }
};
struct O { int v; int f(); int f() volatile; int g() const; int g() const volatile; };
int O::f() { return v; }
int O::f() volatile { return v + 100; }
int O::g() const { return v * 2; }
int O::g() const volatile { return v * 3; }
int main() {
  A a{0}; volatile A va{0}; const A ca{0}; const volatile A cva{0}; volatile A *p = &va; A *q = &a;
  std::printf("%d %d %d %d %d %d %d %d %d %d\n", a.f(), va.f(), p->f(), q->f(), ca.g(), cva.g(), a.g(), va.h(), a.k(5), va.k(5));
  O o{1}; volatile O vo{2}; const O co{3}; const volatile O cvo{4};
  std::printf("%d %d %d %d\n", o.f(), vo.f(), co.g(), cvo.g());
  return 0;
}
