// a plain struct made of an object of a class that derives from it: its base part
#include <stdio.h>
struct P { int a; }; struct D : P { int b; }; struct E1 { int z; }; struct F1 : E1, P { int q; }; struct G1 : D { long w; }; struct W { P p; int z; };
D mk(int n) { D d; d.a = n; d.b = n + 1; return d; }
int g(P p) { return p.a; }
P h(D &d) { return d; }
P h2(F1 &d) { return d; }
D gd = {{41}, 42}; P gp2 = gd; P gp3(gd); P gp4{gd}; F1 gf = {{1}, {2}, 3}; P gp5 = gf; W gw = {{7}, 8};
int f() {
  D ds[2] = {{{1}, 2}, {{3}, 4}}; F1 fs[2] = {{{5}, {6}, 7}, {{8}, {9}, 10}}; G1 gg = {{{11}, 12}, 13};
  P p = ds[0]; P p1(ds[1]); P p2{ds[1]}; P p3 = fs[1]; p = ds[1]; P p4 = gg; const P p5 = mk(20); static P p6 = ds[1]; P p7 = {gg};
  p = fs[1]; const P &r = ds[0]; P ps[2] = {ds[0], fs[1]}; W w = {ds[1], 2}, w2 = {gg, 4}; auto q = static_cast<P>(gg); D *pd = &gg; P p8 = *pd, *pp = pd; P p9 = *pp;
  printf("%d %d %d %d %d %d %d %d %d\n", p.a, p1.a, p2.a, p3.a, p4.a, p5.a, p6.a, p7.a, r.a);
  printf("%d %d %d %d %d %d %d %d\n", ps[0].a, ps[1].a, w.p.a, w.z, w2.p.a, q.a, p8.a, p9.a);
  return g(ds[0]) + g(fs[1]) + h(ds[0]).a + h2(fs[0]).a + P(ds[0]).a;
}
int main() { D arr[2] = {{{1}, 1}, {{2}, 2}}; P loop = {0}; for (P p : arr) loop.a += p.a; printf("%d\n", loop.a);
  printf("%d %d %d %d %d %d\n", f(), gp2.a, gp3.a, gp4.a, gp5.a, gw.p.a); return 0; }
