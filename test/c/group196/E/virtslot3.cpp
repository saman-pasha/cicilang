#include <stdio.h>
struct A { int a = 1; virtual int f(int) { return a; } virtual int g() const { return a + 1; } virtual ~A() {} };
struct B { int b = 10; virtual int f(char) { return b; } virtual int g() { return b + 1; } virtual ~B() {} };
struct D1 : A, B { int f(char) override { return a + b + 100; } int g() const override { return 200; } };
struct D2 : A, B { int f(int) override { return a + b + 300; } int g() override { return 400; } };
struct D3 : A, B { int f(long) { return 500; } int g() volatile { return 600; } };
struct V { int v = 5; virtual int f(int) const { return v; } virtual int f(int) { return v + 1; } }; struct L : virtual V { int f(int) override { return v + 10; } }; struct R : virtual V { int f(int) const override { return v + 20; } }; struct LR : L, R { int k = 0; };
int af(A &a) { return a.f(1) * 1000 + a.g(); } int bf(B &b) { return b.f('c') * 1000 + b.g(); } int vf(V &v) { const V &c = v; return v.f(1) * 100 + c.f(1); }
template <class T> struct TB { virtual int h(T) { return 1; } virtual int h(T) const { return 2; } virtual int h(T *) { return 3; } }; template <class T> struct TD : TB<T> { int h(T) override { return 10; } int h(T *) override { return 30; } }; struct TE : TB<int> { int h(int) const override { return 20; } int h(long) { return 40; } using TB<int>::h; };
int th(TB<int> &t) { const TB<int> &c = t; int x = 0; return t.h(1) * 10000 + c.h(1) * 100 + t.h(&x); }
struct O { virtual int operator[](int i) const { return i; } virtual int operator[](int i) { return i + 1; } virtual O &operator=(int) { return *this; } virtual operator int() const { return 7; } }; struct P : O { int operator[](int i) const override { return i + 100; } P &operator=(int) override { z = 9; return *this; } operator int() const override { return 8; } int z = 0; };
int main() { D1 x; D2 y; D3 z; printf("%d %d %d %d %d %d\n", af(x), bf(x), af(y), bf(y), af(z), bf(z)); V v; L l; R r; LR lr; printf("%d %d %d %d\n", vf(v), vf(l), vf(r), vf(lr)); TB<int> t; TD<int> d; TE e; printf("%d %d %d %d\n", th(t), th(d), th(e), e.h(1L)); P p; O &o = p; const O &co = p; o = 3; printf("%d %d %d %d\n", o[1], co[1], (int) o, p.z);
 int (A::*pa)(int) = &A::f; int (A::*pg)() const = &A::g; int (V::*pv)(int) const = &V::f; int (V::*pw)(int) = &V::f; printf("%d %d %d %d\n", (y.*pa)(1), (x.*pg)(), (lr.*pv)(1), (lr.*pw)(1)); }
