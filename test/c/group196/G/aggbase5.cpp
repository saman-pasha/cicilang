// ... in C++20's parenthesized list of a plain struct, by its name and by its type's (1.6.196)
#include <cstdio>
struct E { }; struct V : E { int x, y; int f() const { return x * 10 + y; } }; union U { V v; int i; }; typedef struct { V v; int z; } T; struct W { U u; T t; }; using WA = W;
struct B0 : E { int x; }; struct D : B0 { int y; }; struct H { D d; int z; }; H g = { { { {}, 1 }, 2 }, 3 };   // a base's own list, its empty base's item in it
template <class X> X mk(int k) { return X({ { {}, k, 5 } }, { { {}, 1, k }, 2 }); }
int main() { auto a = W({ { {}, 1, 2 } }, { { {}, 3, 4 }, 5 }); auto b = WA({ { {}, 1, 3 } }, { { {}, 3, 5 }, 6 }); W c({ { {}, 1, 4 } }, { { {}, 3, 6 }, 7 }); W *d = new W({ { {}, 1, 5 } }, { { {}, 3, 7 }, 8 });
  std::printf("%d %d %d %d %d %d %d %d\n", a.u.v.f(), a.t.v.f(), b.u.v.f(), b.t.v.f(), c.u.v.f(), c.t.z, d->u.v.f(), d->t.v.f()); auto e = mk<W>(7); std::printf("%d %d %d\n", e.u.v.f(), e.t.v.f(), e.t.z); H h = { { { {}, 4 }, 5 }, 6 };
  std::printf("%d %d %d %d %d %d\n", g.d.x, g.d.y, g.z, h.d.x, h.d.y, h.z); delete d; }
