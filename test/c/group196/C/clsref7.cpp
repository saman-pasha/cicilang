#include <cstdio>
struct S { int a; }; enum E { e1, e2 }; struct Cv { operator int() const { return 7; } }; struct Base { int b; Base(int x) : b(x) {} };
struct K { int v; K(int x) : v(x) {} K(const char *s) : v(s[0]) {} K(S s) : v(s.a) {} };
struct L { int v; L(double d) : v((int)d) {} L(int *p) : v(*p) {} }; struct N { int v; N(int &r) : v(r) { r = 5; } }; struct Oo { int v; Oo(E e) : v(e) {} Oo(void *) : v(9) {} };
struct Dr : Base { using Base::Base; }; struct Cc { int v; Cc(const int &x) : v(x) {} Cc(bool b, char c) : v(b + c) {} }; struct CK { operator K() const { return K(11); } }; struct KD : K { KD() : K(4) {} };
struct F { int (*f)(int); F(int (*g)(int)) : f(g) {} }; int dbl(int x) { return 2 * x; } int ovl(int x) { return x; } int ovl(double) { return 1; } struct Nu { int v; Nu(const int *p) : v(p ? *p : -1) {} };
int main() { int i = 3; const int ci = 4; int ar[2] = {8, 9}; Cv cv;
  K a(1), b("x"), c(S{2}), d(a), e = 5, f{6}, g(cv), h('c'), k(CK{}), kk(KD{}), k3 = b; L l1(2), l2(3.5f), l3(&i), l4(ar); N n(i); Oo o1(e2), o2(&i), o3(nullptr); Dr dr(12), dr2(dr); Cc c1(1), c2(ci), c3(2.5), c4(true, 'a'), c5(i);
  F f1(dbl), f2(&dbl), f3(ovl), f4([](int x) { return x + 1; }); Nu n1(0), n2(nullptr), n3(&i), n4(ar), n5(&ci); Base bb(dr); Base *pb = new Base(3); K *pk = new K("z"); 
  printf("%d %d %d %d %d %d %d %d %d %d %d | %d %d %d %d | %d %d | %d %d %d | %d %d | %d %d %d %d %d\n", a.v, b.v, c.v, d.v, e.v, f.v, g.v, h.v, k.v, kk.v, k3.v, l1.v, l2.v, l3.v, l4.v, n.v, i, o1.v, o2.v, o3.v, dr.b, dr2.b, c1.v, c2.v, c3.v, c4.v, c5.v);
  printf("%d %d %d %d | %d %d %d %d %d | %d %d %d\n", f1.f(3), f2.f(4), f3.f(5), f4.f(6), n1.v, n2.v, n3.v, n4.v, n5.v, bb.b, pb->b, pk->v); delete pb; delete pk;
}
