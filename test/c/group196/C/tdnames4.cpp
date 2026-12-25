// 1.6.214: typedefs that define their tag or an unnamed one, in two namespaces and at file scope
extern "C" int printf(const char *, ...);
namespace a { typedef struct { int v; } P; typedef struct { int v; } R; int f(P p) { return p.v; } int f(R r) { return r.v * 2; } enum E { q }; typedef struct { P p; R r[2]; } W; }
namespace b { typedef struct { long v; } P; int f(P p) { return (int) p.v * 3; } struct U { P p; }; }
typedef struct { short v; } P; int f(P p) { return p.v * 4; } typedef union { int i; float g; } V, *VP; typedef const struct { int c; } K; typedef struct { int z; } *ZP, Z; typedef struct { int e[3]; } AA[2];
extern "C" { typedef struct { int h; } H; int fh(H h) { return h.h; } }
int g(V v) { return v.i; } int g(VP v) { return v->i + 1; } int g(ZP z) { return z->z; } int g(Z z) { return z.z + 5; }
template <class T> struct B { static int n() { return sizeof(T); } }; template <> struct B<a::P> { static int n() { return 100; } }; template <> struct B<b::P> { static int n() { return 200; } }; template <> struct B<K> { static int n() { return 300; } };
int main() { a::P x{1}; a::R y{2}; b::P z{3}; P w{4}; V v; v.i = 7; Z s{8}; K k{9}; AA aa = {{{1, 2, 3}}, {{4, 5, 6}}}; a::W ww{{1}, {{2}, {3}}}; b::U u{{5}}; H h{6};
  printf("%d %d %d %d\n", a::f(x), a::f(y), b::f(z), f(w)); printf("%d %d %d %d %d %d\n", g(v), g(&v), g(&s), g(s), k.c, aa[1].e[2]); printf("%d %d %d %d\n", B<a::P>::n(), B<b::P>::n(), B<P>::n(), B<K>::n()); printf("%d %d %d\n", f(ww.r[1]), f(u.p), fh(h)); }
