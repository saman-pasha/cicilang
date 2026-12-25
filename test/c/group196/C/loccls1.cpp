extern "C" int printf(const char *, ...);
struct S { using I = short; enum E { e1 = 4, e2 }; static int z; int m = 1; static int sf() { return 11; } struct N { int q; };
  int f() { struct A { I x; E e; N n; int g() { return z + sf() + e2 + x; } int h(S *s) { return s->priv + s->m; } }; A a{ 3, e1, { 6 } }; return a.g() * 1000 + a.h(this) + sizeof(a) + a.e + a.n.q; } private: int priv = 20; };
int S::z = 100; struct O { struct S2 { typedef long L; int w() { struct B { L l; S2 *me; }; B b{ 1, this }; return sizeof(b.l) + (b.me == this); } }; };
template <class T> struct Q { using V = T; struct In { V v; int go() { struct C { V a; In *i; int s() { return i->v + a; } }; C c{ 5, this }; return c.s(); } }; };
int main() { S s; O::S2 o; Q<int>::In i{ 7 }; printf("%d %d %d\n", s.f(), o.w(), i.go()); }
