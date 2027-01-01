// 1.6.214: a union of data members alone that defines a class, whose name is the union's ([class.nest]/1), beside others of the name
extern "C" int printf(const char *, ...); struct S { double d; };
union U { struct S { char v; } s; int i; }; union V { struct S { short v; }; S s; int i; }; struct P { S s; int j; }; int f(U::S) { return 1; } int f(V::S) { return 2; } int f(S) { return 3; }
union F { float f; struct Bits { unsigned m : 23, e : 8, s : 1; } b; unsigned u; unsigned char c[4]; }; F g = { 1.5f }; F ga[2] = { { 1.0f }, { 2.0f } }; union F gz; const F gc = { 0.5f }; static F mk(float x) { F r; r.f = x; return r; }
union L { struct S { int v; S *next; } s; long l; }; struct H { L u; int k; }; void z(L *u) { u->s.next = &u->s; u->s.v = 1; } L arr[3]; L r(L u) { u.l = 7; return u; }
struct O { union U { struct S { char v; } s; int i; } u; }; int fo(O::U::S x) { return x.v; } union W { union S { char v; int w; }; S s; int i; }; template <class T> struct Q { T t; };
class C { union U { struct S { char v; }; S s; int i; } u; union { struct { int a, b; }; long l; }; public: C() { u.i = 0; u.s.v = 4; l = 0; a = 1; b = 2; } int g() { U::S t = u.s; return t.v + a + b; } }; template <class T> struct QU { union U { struct S { T v; } s; int i; }; U u; T g() { typename U::S t = u.s; return t.v; } };
int local() { union U { struct S { char v; }; S s; int i; }; union V { struct S { short v; } s; int i; }; U u; u.s.v = 3; U::S t = u.s; V v; v.s.v = 4; V::S w = v.s; auto l = [&] { U x = u; return x.s.v; }; return t.v * 1000 + w.v * 100 + sizeof(U::S) * 10 + sizeof(V::S) + l(); }
int main() {
  U u; V v; P p; printf("%d %d %d %d %d %d %d\n", (int)sizeof(U::S), (int)sizeof(V::S), (int)sizeof(S), (int)sizeof(p.s), f(u.s), f(v.s), f(p.s));
  F x; x.f = -2.0f; F y = { 1.5f }; F zz{}; F w = x; F *q = &w; q->f = 3; F::Bits b = x.b; b.e++; x.b = b; printf("%u %u %u %u %g %g %u %g %g %g %u %d %d %u\n", x.b.m, x.b.e, x.b.s, y.u, y.f, w.f, zz.u, g.f, ga[1].f, gc.f, mk(2.0f).b.e, (int)sizeof(F), (int)alignof(F), gz.u);
  H h = { { { 1, nullptr } }, 2 }; z(&h.u); L lu = { { 4, nullptr } }; arr[1] = lu; L *n = new L; n->l = 3; long k = n->l; delete n; printf("%d %d %ld %ld %d %d\n", h.u.s.next->v, arr[1].s.v, r(lu).l, k, __is_trivially_copyable(L), __is_pod(L));
  O o; o.u.s.v = 3; Q<W::S> qw; qw.t.w = 5; C c; QU<short> qs; qs.u.s.v = 6; printf("%d %d %d %d %d\n", fo(o.u.s), qw.t.w, c.g(), qs.g(), local()); return 0; }
