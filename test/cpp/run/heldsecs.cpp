// A VIRTUAL BASE'S OWN SECOND BASE (1.6.151): `D2 : X2' over `X2 : virtual V2' and `V2 : P1, P2' holds V2, and its constructor
// stores its own table at P2 inside V2, so that a call through a P2 * reaches X2's override, as clang++'s code does; X2's base
// variant stores its construction table there from the VTT while D2 builds it, and P2's function called in X2's constructor
// is X2's. Until 1.6.151 P2 kept V2's own table: the call reached P2::f2
#include <cstdio>
struct P1 { int p1 = 1; virtual int f1() const { return 1; } virtual ~P1() {} };
struct P2 { int p2 = 2; virtual int f2() const { return 2; } virtual ~P2() {} };
struct V2 : P1, P2 { int v = 3; };
int seen[8], ns;
struct X2 : virtual V2 { int x = 4; X2() { seen[ns++] = static_cast<P2 *>(this)->f2(); } int f2() const override { return 40 + x; } };
struct D2 : X2 { int d = 5; D2() { seen[ns++] = static_cast<P2 *>(this)->f2(); } };
struct E2 : D2 { int e = 6; int f1() const override { return 60 + e; } int f2() const override { return 70 + e; } };
int main() {
  D2 d; X2 x; E2 e;
  P2 *a = &d; P2 *b = &x; P2 *c = &e; P1 *p = &e;
  std::printf("%d %d %d %d\n", a->f2(), b->f2(), c->f2(), p->f1());
  for (int i = 0; i < ns; i++) std::printf("%d%c", seen[i], i + 1 < ns ? ' ' : '\n');
  P2 *h = new E2; std::printf("%d\n", h->f2()); delete h;
  return 0;
}
