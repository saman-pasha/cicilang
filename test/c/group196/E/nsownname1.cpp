extern "C" int printf(const char *, ...);
namespace n { struct n { int k; int f() { return k; } static int s() { return 3; } n *self() { return this; } }; n s = { 4 }; int g(n *p) { n q = { 8 }; return p->k + q.k; } struct n mk() { return n{ 9 }; } }
namespace a { namespace b { struct a { int x; }; struct b { int y; }; a av = { 1 }; b bv = { 2 }; typedef int c; int h() { return a{ 5 }.x + b{ 6 }.y; } } int k() { return b::a{ 7 }.x + b::b{ 8 }.y; } }
namespace t { template <class X> struct t { X x; }; t<int> v = { 11 }; } namespace c { int z = 12; } namespace u { union u { int i; float f; }; u o = { 13 }; }
namespace e { typedef struct { int m; } e; e o = { 14 }; class W { public: int w = 15; }; }

int g_(n::n *p) { return n::g(p); }
struct D : n::n { int d = 1; };
int main() { n::n &w = n::s; n::n x = { 5 }; ::n::n y = x; using m = n::n; m z = w; D d; d.k = 2;
  printf("%d %d %d %d %d %d %d %d %d\n", w.k, x.f(), n::n::s(), y.self()->k, n::g(&x), n::mk().k, z.k, d.k, g_(&y));
  printf("%d %d %d %d %d %d %d %d %d\n", a::b::av.x, a::b::bv.y, a::b::h(), a::k(), t::v.x, t::t<int>{ 1 }.x, c::z, u::o.i, e::o.m); a::b::c q = 3; e::e oo = { 4 }; u::u uu = u::o; printf("%d %d %d\n", q, oo.m, uu.i); }
