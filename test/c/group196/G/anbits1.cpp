#include <stdio.h>
struct R { int : 3; int c; }; struct S { int a; int : 0; int b; R r; int d[2]; }; union U { int : 4; int u; }; struct O { S s; int e; };
struct D { int a = 1; int : 5; int b = 2; int : 7; int c; }; struct B { long : 64; long b; }; struct E : B { int : 3; int e; };
S g = { 1, 2, { 3 }, { 4, 5 } }; D gd = { 7, 8, 9 }; U gu = { 6 }; O go = { { 1, 2, { 3 }, 4, 5 }, 6 }; int k = 3; D gr = { k, k + 1, k + 2 };
S f(int k) { return S{k, k + 1, {k + 2}, {k + 3, k + 4}}; }
template<class T> T mk(int a, int b, int c) { return T{a, b, c}; }
int main(void) { int k = 1; S s = f(k); U u = {k}; O o = {{k, 2, {3}, {4, 5}}, 6}; D d = { k, k + 1, k + 2 }, d2 = { k }, d3 = { .a = k, .c = 4 }; E e = { { k }, 5 }; D *n = new D{ 3, 4, k }; D arr[2] = { { 1, k, 3 }, { 4, 5, k } }; auto [x, y, z] = d; static D st = { 5, 6, 7 };
 printf("%d %d %d %d %d\n", s.a, s.b, s.r.c, s.d[0], s.d[1]); printf("%d %d %d %d %d\n", u.u, o.s.b, o.s.r.c, o.s.d[1], o.e); printf("%d %d %d %d %d %d %d %d %d\n", d.a, d.b, d.c, d2.a, d2.b, d2.c, d3.a, d3.b, d3.c); printf("%ld %d %d %d %d %d %d\n", e.b, e.e, n->b, n->c, arr[0].b, arr[1].c, arr[1].a);
 printf("%d %d %d %d %d %d\n", x, y, z, st.b, st.c, mk<D>(1, 2, 3).c); printf("%d %d %d %d %d %d %d %d %d %d %d\n", g.b, g.r.c, g.d[1], gd.b, gd.c, gu.u, go.s.r.c, go.s.d[1], go.e, gr.b, gr.c); delete n; return 0; }
