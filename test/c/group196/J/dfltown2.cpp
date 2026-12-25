// what a default argument and a default member initializer may name: an instance's own types, enumerators, statics and nested classes, a base's, a type's value, a string, a temporary that the call destroys
#include <stdio.h>
int z(int a) { return a + 100; }
template <class T> struct V { typedef T vt; enum E { E1, E2 }; static const int k1 = 3; static int z() { return 8; } struct I { int q; I(int a = 2, vt b = vt()) : q(a + b) { } };
  int f(int a, vt v = vt(), int e = E2, int b = k1, int c = z(), I i = I(), I j = I(z())) { return a + v + e * 10 + b + c + i.q + j.q; } T q; };
template <class T> struct B { typedef int bt; static int bs() { return 6; } enum { BE = 3 }; };
struct D : B<int> { int f(bt a = bt(), int b = bs(), int c = BE) { return a + b * 10 + c; } };
template <class T> struct F : B<T> { int f(typename B<T>::bt a = typename B<T>::bt(), int b = B<T>::bs(), int c = F::BE) { return a + b * 100 + c; } };
struct Base { int b; }; struct Der : Base { Der(int k) { b = k; } }; Der der(11);
int bases(Base *p = &der, const Base &c = der, Base e = der, Base n = Base()) { return p->b + c.b + e.b + n.b; }
struct Loud { int n; Loud(int k) : n(k) { } ~Loud() { printf("~%d ", n); } int size() const { return n; } };
int loud(const Loud &l = Loud(3), int k = Loud(4).size(), const char *s = "xyz", double d = 2.5 * 2) { return l.n * 100 + k * 10 + s[2] - 'x' + (int)d; }
template <class T> T h(T v = T(), T w = T(3) + 1) { return v + w; }
struct S { int k = 3 + 4; const S *p = this; int q = k * 2; const char *t = "tt"; int u = t[1] == 't'; S() { } S(int) : k(2) { } };
struct Raw { int a, b = 5; int c = b + 1; }; struct Holder { Raw r = Raw(); Raw s{1, 2}; char w[4] = "ab"; char v[3]; Holder() : v{"c"} { } };
int glob = 3; int &r(int *p = &glob, int y = (glob = 4)) { *p += y; return glob; }
int main() { V<int> v; D d; F<char> f; printf("%d %d %d\n", v.f(1), d.f(), f.f()); printf("%d %d %d\n", bases(), h<int>(), h(2)); int l = loud(); printf("%d\n", l);
  S s, t(1); printf("%d %d %d %d %d\n", s.q, t.q, s.u, s.p == &s, t.p == &t); Holder o; printf("%d %d %d %d %d %s %s\n", o.r.a, o.r.c, o.s.a, o.s.b, o.s.c, o.w, o.v); printf("%d %d\n", r(), glob); return 0; }
