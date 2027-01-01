extern "C" int printf(const char *, ...);
namespace q { struct M { int k; double d; }; struct A { struct B { int k; int two() const { return 2 * k; } }; struct C { int a[2]; }; }; union U { int i; float f; }; struct R { int k; int g() { return k; } }; }
struct O { struct I { int x, y; }; I i; int s() const { return i.x + i.y; } };
int f(q::M m) { return m.k; }
int main() { auto a = q::M{10, 1.5}; auto b = q::A::B{3}; auto c = q::A::C{{4, 5}}; auto c2 = q::A::C{6, 7}; auto u = q::U{8}; auto r = q::R{9}; auto o = O::I{1, 2}; O p{O::I{5, 6}};
  const auto &z = q::M{11}; q::M y = q::M{12}; auto *n = new q::M(q::M{13, 2.5}); int w = q::M{14}.k + q::R{15}.g();
  printf("%d %g %d %d %d %d %d %d %d %d %d %d %d %g %d %d\n", a.k, a.d, b.two(), c.a[1], c2.a[0], u.i, r.g(), o.y, p.s(), z.k, y.k, f(q::M{1}), n->k, n->d, w, f({2})); delete n; }
