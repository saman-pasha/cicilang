// ... in a cast, an assignment, an argument, a return, new-expressions, globals that the run time makes and beside a base with storage (1.6.196)
#include <cstdio>
#include <new>
struct E { }; struct V : E { int x, y; int f() const { return x * 10 + y; } }; struct F { int o; }; struct F2 { int q; }; struct G : E, F { int p; }; struct G2 : F, F2 { int p; }; struct G3 : F, E { int p; }; struct H { V v; int z; }; struct P { V v[2]; int k; };
int h() { return 6; } H gh = { { {}, h(), 2 }, h() }; V ga[2] = { { {}, h() }, { {}, 1, h() } }; G gg = { {}, { 4 }, 5 }; G2 g2 = { { 4 }, { 3 }, 5 }; G3 g3 = { { 4 }, {}, 5 }, g4 = { 4, {}, 6 }; P gp = { { { {}, 1, 2 }, { {}, 3 } }, 5 };
int hf(H h) { return h.v.f() + h.z; } int hr(const H &h) { return h.v.f() - h.z; } H mk() { return { { {}, 3, 4 }, 5 }; } P mp(int k) { return P{ { { {}, k, 2 }, { E{}, k } }, 5 }; }
int main() {
  auto t = H{ { {}, 6, 7 }, 8 }; H a; a = { { {}, 6, 7 }, 9 }; H *n = new H{ { {}, 5, 7 }, 8 }; V *w = new V[2]{ { {}, 1, 2 }, { {}, 3, 4 } }; alignas(H) char buf[sizeof(H)]; H *b = new (buf) H{ { {}, 4, 7 }, 8 };
  static H s = { { {}, 2, 7 }, 8 }; static G sg = { {}, { 7 }, 8 }; G lg = { {}, { 3 }, 4 }; P p = { { { E{}, 1, 9 }, { {}, 8 } }, 5 }; P c[2] = { { { { {}, 1 } }, 2 }, { { { {}, 3 }, { {}, 4, 1 } }, 5 } };
  std::printf("%d %d %d %d %d %d %d %d %d %d %d\n", gh.v.f(), gh.z, ga[0].f(), ga[1].f(), gg.o, gg.p, g2.q, g3.o, g3.p, g4.p, gp.v[1].f());
  std::printf("%d %d %d %d %d %d %d\n", hf(t), hf(a), hf(*n), w[1].f(), hf(*b), hf({ { {}, 6, 7 }, 8 }), hr({ { E{}, 1, 7 }, 8 })); std::printf("%d %d %d %d %d %d %d %d %d %d\n", hf(mk()), mp(4).v[1].f(), mp(4).v[0].f(), hf(s), sg.o, sg.p, lg.o, lg.p, p.v[1].f(), c[1].v[1].f()); delete n; delete[] w; }
