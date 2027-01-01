// the items of an aggregate's empty bases in nested lists, at every site (1.6.196)
#include <cstdio>
#include <string>
struct E { }; struct V : E { int x, y; int f() const { return x * 10 + y; } }; struct Q : E { std::string s; int k; };
struct H { V v; int z; }; struct H2 { int z; V v[2]; Q q; }; struct F { int o; }; struct G : E, F { int p; };
V gv = { {}, 1, 2 }; H gh = { { {}, 1, 2 }, 3 }; H2 g2 = { 1, { { {}, 1, 2 }, { {}, 3 } }, { {}, "ab", 5 } }; G gg = { {}, { 4 }, 5 };
struct M { V v; Q q; H h; G g; M() : v{ {}, 3, 4 }, q{ {}, "cd", 6 }, h{ { {}, 5, 6 }, 7 }, g{ {}, { 8 }, 9 } {} M(int k) : v{ E{}, k }, q{ E(), "e" }, h{ { E{}, k }, k }, g({ {}, { k }, k }) {} }; struct N { V v = { {}, 8, 9 }; Q q{ {}, "gh", 1 }; };
struct P : V { P() : V{ {}, 5, 5 } {} };
int main() { V a = { {}, 1, 2 }, b[2] = { { {}, 3, 4 }, { E{}, 5 } }; H h{ { {}, 6, 7 }, 8 }; Q q = { {}, "zz", 3 }; auto t = V{ {}, 9, 1 }; V *n = new V{ {}, 7, 7 }; static V s = { {}, 1, 9 }; V as; as = { {}, 2, 3 };
  std::printf("%d %d %d | %d %d %d %s %d | %d %d %d\n", gv.f(), gh.v.f(), gh.z, g2.z, g2.v[0].f(), g2.v[1].f(), g2.q.s.c_str(), g2.q.k, gg.o, gg.p, a.f());
  std::printf("%d %d %d %d %s %d %d %d %d %d\n", b[0].f(), b[1].f(), h.v.f(), h.z, q.s.c_str(), q.k, t.f(), n->f(), s.f(), as.f()); delete n;
  M m, l(4); N o; P p; std::printf("%d %s %d %d %d %d %d\n", m.v.f(), m.q.s.c_str(), m.q.k, m.h.v.f(), m.h.z, m.g.o, m.g.p); std::printf("%d %s %d %d %d %d %d | %d %s %d %d\n", l.v.f(), l.q.s.c_str(), l.q.k, l.h.v.f(), l.h.z, l.g.o, l.g.p, o.v.f(), o.q.s.c_str(), o.q.k, p.f()); }
