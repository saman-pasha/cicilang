// ... in a plain union, whose first member is an aggregate with an empty base, at each site (1.6.196)
#include <cstdio>
#include <new>
struct E { }; struct V : E { int x, y; int f() const { return x * 10 + y; } }; union U { V v; int i; }; typedef struct { V v; int z; } T; struct W { U u; T t; }; using UA = U; using WA = W; using VA = V; struct K { V v; int f() const { return v.f(); } }; using KA = K;
int h() { return 6; } U gu = { { {}, 1, 3 } }, gr = { { {}, h(), 3 } }; int uf(U u) { return u.v.f(); } int ur(const U &u) { return u.v.f(); } U um() { return { { {}, 9, 1 } }; }
struct M { U u; T t; U d = { { {}, 2, 2 } }; M() : u{ { {}, 1, 2 } }, t{ { {}, 3, 4 }, 5 } {} M(int k) : u({ { {}, k, k } }), t({ { {}, k, 1 }, 2 }) {} };
template <class X> X mk(int k) { return X{ { {}, k, 5 } }; }
int main() {
  U u = { { {}, 1, 2 } }; auto w = U{ { {}, 3, 4 } }; auto w2 = UA{ { {}, 3, 5 } }; U a; a = { { {}, 5, 6 } }; U *n = new U{ { {}, 6, 7 } }; alignas(U) char buf[sizeof(U)]; U *b = new (buf) U{ { {}, 4, 7 } }; U *c = new U[2]{ { { {}, 1, 1 } }, { { {}, 2, 1 } } };
  T t = { { {}, 1, 2 }, 3 }; auto k = T{ { {}, 1, 3 }, 3 }; t = { { {}, 1, 4 }, 4 }; T *q = new T{ { {}, 1, 5 }, 3 }; W x = { { { {}, 1, 2 } }, { { {}, 3, 4 }, 5 } }; M m, l(4); static U s = { { {}, 7, 7 } }; U e[2] = { { { {}, 1, 9 } }, { { {}, 8 } } };
  std::printf("%d %d %d %d %d %d %d %d %d %d\n", gu.v.f(), gr.v.f(), u.v.f(), w.v.f(), w2.v.f(), a.v.f(), n->v.f(), b->v.f(), c[1].v.f(), uf({ { {}, 8, 8 } })); std::printf("%d %d %d %d %d %d %d\n", ur({ { E{}, 1, 8 } }), um().v.f(), t.v.f(), k.v.f(), q->v.f(), x.u.v.f(), x.t.v.f());
  auto y = WA{ { { {}, 1, 2 } }, { { {}, 3, 4 }, 5 } }; auto z = VA{ {}, 1, 2 }; auto kk = KA{ { {}, 6, 2 } }; std::printf("%d %d %d\n", y.t.v.f(), z.f(), kk.f());
  std::printf("%d %d %d %d %d %d %d %d %d\n", m.u.v.f(), m.t.v.f(), m.d.v.f(), l.u.v.f(), l.t.v.f(), s.v.f(), e[0].v.f(), e[1].v.f(), mk<U>(3).v.f()); delete n; delete[] c; delete q; }
