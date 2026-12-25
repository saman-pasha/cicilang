// an aggregate's object from a list in parentheses, the copy of the list's (1.6.196)
#include <cstdio>
struct Q { int a, b; };
struct W { Q q; Q r; int e; };
struct V { int v[3]; };
struct K { int a, b; int f() const { return a + b; } };
struct D { int a = 4, b = 5; };
Q g({ 5, 6 });
K gk({ 5, 6 });
static V gv({ 1, 2, 3 });
W gw({ 1, 2, 3, 4, 5 });
int main() {
  static Q sq({ 7, 8 }); V v({ 1, 2, 3 }); W w({ 1, 2, 3 }), x({ { 1, 2 }, { 3 } }); K k({ 3, 4 }); D d({ 9 }); const Q c({ 1, 2 }); Q z({ .b = 3 });
  V y = V({ 4, 5, 6 }); W t = W({ 1, 2, 3, 4 }); K *p = new K({ 8, 9 }); W *q = new W({ 1, 2, 3 }); V *r = new V({ 7, 8, 9 });
  Q m(Q({ 3, 4 })); Q o = Q({ .a = 8 }); int i = K({ 1, 2 }).f();
  std::printf("%d %d %d %d %d\n", g.b, gk.f(), gv.v[2], gw.r.b, gw.e);
  std::printf("%d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d\n", sq.b, v.v[2], w.r.a, w.r.b, x.r.a, x.e, k.f(), d.a, d.b, c.b, y.v[1], t.r.b, p->f(), q->r.a, r->v[2], m.b, i, z.b); std::printf("%d %d\n", o.a, o.b);
  delete p; delete q; delete r;
}
