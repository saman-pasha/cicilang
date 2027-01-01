extern "C" int printf(const char *, ...);
struct T { int a = 1; }; enum e { A = 2 }; union U { int i; }; struct S { int k = 3; }; class C { public: int c = 4; };
namespace n {
  struct T { int a = 11; }; enum e { B = 12 }; int S(int x) { return x; } class C { public: int c = 14; friend struct T; };
  struct T t; enum e v = B; struct S s; class C c; struct T *p = &t; struct T f(struct T x) { x.a++; return x; }
  struct F; struct F *fp; struct F { int q = 5; struct T t; }; int sz() { return sizeof(struct T) + sizeof(union U); }
  namespace m { struct T t2; struct S s2; struct T { int a = 21; }; struct T t3; }
}
struct F { int q = 6; }; struct F ff;
using namespace n::m;
int main() { struct ::T g; struct n::F nf; printf("%d %d %d %d %d %d %d %d %d %d %d %d %d %d\n", n::t.a, n::v, n::s.k, n::c.c, n::p->a, n::f(n::t).a, nf.q, nf.t.a, n::sz(), n::m::t2.a, n::m::s2.k, n::m::t3.a, ff.q, g.a); }
