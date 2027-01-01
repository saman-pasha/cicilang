#include <cstdio>
#include <vector>
struct M { int a; M(int k = 0) : a(k) {} M(const M &) = default; M &operator=(const M &o) { a = o.a + 1; return *this; } }; struct N { int b; N &operator=(int x) { b = x; return *this; } };
struct B : M { int q = 0; }; struct C { int z; N n; }; struct D : N, M { long l; }; struct U { union { int i; float f; }; M m; char s[6]; }; struct E { E() {} B b; const char *p = "x"; }; template<class T> struct T2 { T a, b; }; namespace n { struct K { M m[2]; struct I { M k; } i; }; }
struct Z { M a; Z &operator=(const Z &) = default; }; struct Y { M a; ~Y() {} int arr[3]; };
struct F { M m; int k; }; F make(int a) { F f; f.m.a = a; f.k = a; return f; }
int main() { B b, b2; b2.a = 3; b2.q = 4; b = b2; C c, c2; c2.z = 1; c2.n.b = 6; c = c2; D d, d2; d2.a = 7; d2.b = 8; d2.l = 9; d = d2; std::printf("%d %d %d %d %d %d %d\n", b.a, b.q, c.z, c.n.b, d.a, d.b, (int)d.l);
  U u = { 5, M(2), "hello" }, v = { 0, M(1), "" }; v = u; E e, e2; e2.b.a = 9; e2.p = "y"; e = e2; T2<M> t, t2; t2.b.a = 11; t = t2; std::printf("%d %d %s %d %s %d\n", v.i, v.m.a, v.s, e.b.a, e.p, t.b.a); n::K k, k2; k2.m[1].a = 20; k2.i.k.a = 21; k = k2; k.i = k2.i; Z z, z2; z2.a = 30; z = z2; Y y, y2; y2.a.a = 40; y2.arr[2] = 5; y = y2; std::printf("%d %d %d %d %d\n", k.m[1].a, k.i.k.a, z.a.a, y.a.a, y.arr[2]);
  F f; f = make(50); std::printf("%d %d\n", f.m.a, f.k); struct L { M m; } l, l2; l2.m.a = 60; l = l2; (l = l2).m.a++; std::vector<F> vf(2); vf[0].m.a = 1; vf[1] = vf[0]; vf.push_back(f); std::printf("%d %d %d\n", l.m.a, vf[1].m.a, vf[2].m.a); F fa[2]; fa[1] = fa[0]; F *p = &fa[0]; *p = fa[1]; std::printf("%d %d\n", fa[1].m.a, p->m.a); return 0; }
