typedef int old_t __attribute__((deprecated("use new")));
using old2 [[deprecated]] = long;
struct [[deprecated("old class")]] C { int a; C(); C *next; void f(C *); };
enum [[deprecated]] E { e0 };
enum F { f0, f1 [[deprecated]] };
enum class [[deprecated]] G { g0 };
struct S { [[deprecated("no")]] int a; int b; [[deprecated]] void f(); [[deprecated]] static int s; typedef int in_t [[deprecated]]; void h() { f(); a = 1; this->a = 2; s = 3; in_t q; } };
old_t a;
old_t *b, bb;
old_t f(old2 x, old_t *y) { return (old_t)x; }
[[deprecated]] old_t f2(old2 x) { old_t z = 1; return z; }
struct T { old_t m; C c; old_t g(old_t); E e; };
template <class X> struct V { X x; old_t y; };
V<old_t> v;
C::C() { }
void C::f(C *p) { C q; }
int main() {
  old_t c = 1; const old_t d = sizeof(old_t);
  { int old_t = 3; c = old_t; }
  E e = e0; F k = f1; k = F::f1; G gg = G::g0;
  S s; s.a = 1; s.f(); (&s)->a++; S::s = 2; int S::*p = &S::a;
  auto l = [](old_t w) { return static_cast<old_t>(w); };
  for (old_t i = 0; i < 2; i++) { }
  C *cp = new C; delete cp; struct C cc;
  S::in_t zz = 0;
  switch (k) { case f1: break; default: ; }
  typedef old_t loc_t; loc_t lt = 1;
  return c + d + zz + lt + l(1);
}
