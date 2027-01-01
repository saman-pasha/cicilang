// elaborated names with a scope, struct n::S, union n::U, enum n::E and class n::C, where the bare names stand: a parameter, a
// pointer's and a reference's, a result, a member, a block's object, an overload and a template's argument (1.6.89)
#include <cstdio>
namespace n { struct S { int a; }; union U { int i; float f; }; enum E { A = 3, B }; enum class K { X = 7 }; class C { public: int c; }; }
int f1(struct n::S s) { return s.a; }
int f2(struct n::S *p) { return p->a; }
int f3(const struct n::S &r) { return r.a; }
struct n::S f4(int v) { struct n::S s = {v}; return s; }
int f5(union n::U u) { return u.i; }
int f6(enum n::E e) { return e; }
int f7(enum n::K k) { return (int)k; }
int f8(class n::C c) { return c.c; }
struct H { struct n::S m; class n::C *pc; };
int f9(struct n::S s) { return s.a + 1; }
int f9(int x) { return x; }
template <class T> int tf(T t) { return t.a; }
int main(int argc, char **argv) {
  struct n::S s = {argc + 1};
  union n::U u; u.i = 5;
  class n::C c; c.c = 9;
  H h = {{11}, &c};
  printf("%d %d %d %d %d %d %d %d %d %d %d %d\n", f1(s), f2(&s), f3(s), f4(4).a, f5(u), f6(n::B), f7(n::K::X), f8(c), h.m.a + h.pc->c, f9(s), f9(2), tf<struct n::S>(s));
  return 0;
}
