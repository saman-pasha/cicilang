// ... and where a class, a namespace, a lambda and a statement of a function have one (1.6.214)
extern "C" int printf(const char *, ...);
struct In { int a; int get() const { return a; } }; typedef In V; typedef int T; V gv = { 5 }; T gt = 7; typedef double D; D gd = 1.5; V mkv(int k) { V v = { k }; return v; }
struct Out { double a; double get() const { return a * 100; } };
struct A { typedef Out V; typedef char T; using D = long; V v = { 0.5 }; int m() { gt = 300; gv.a++; return gv.get() + gt + (int)v.get() + (int)sizeof(gt) + (int)sizeof(T); } double d() { return gd + 1; } int k() { return mkv(3).get() + (int)mkv(4).a; } int l() { auto x = gv; auto *p = &gv; auto t = gt; t += 1000; return x.get() + p->a + t; } };
template <class V> int tm(V x) { return gv.get() + (int)x + (int)sizeof(gv); } template <class T> struct B { T t; int f() { gt = 1000; return gt + (int)t + (int)sizeof(gt); } typedef Out V; int g() { return gv.get(); } };
namespace n { typedef Out V; V nv = { 2 }; int f() { return gv.get() + (int)nv.get(); } }
int lam() { V v = { 1 }; auto f = [&](int k) { typedef Out V; V w = { 0.01 }; return v.get() + (int)w.get() + k; }; typedef int V; V z = f(1); return z + v.a; }
int cond(V p) { if (p.a) { typedef Out V; V q = { 1 }; p.a += (int)q.a; for (int i = 0; i < 2; i++) { typedef char V; V c = 1; p.a += c + p.get(); } } else { using V = long; V z = 0; p.a = z; } return p.get(); }
int main() { A a; B<char> b{ 1 }; printf("%d %g %d %d\n", a.m(), a.d(), a.k(), a.l()); printf("%d %d %d %d %d %d %d\n", tm(1.5), b.f(), b.g(), n::f(), lam(), cond(gv), cond(V{ 0 })); return 0; }
