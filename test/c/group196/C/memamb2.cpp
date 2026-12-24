#include <cstdio>
struct A { int x = 1; int f() { return 10; } static int s; enum { e = 5 }; typedef int T; virtual int v() { return 1; } virtual ~A() {} };
int A::s = 3;
struct B { int x = 2; int f() { return 20; } int only = 7; };
struct C : A, B { using A::x; using B::f; int g() { return x + f() + only; } int h() { return A::x * 100 + B::x + A::f() + B::f(); } };
struct R { int r = 4; static int z; int m() { return r; } typedef long U; enum K { k1 = 6 }; }; int R::z = 9;
struct R1 : R { int o = 1; }; struct R2 : R { int p = 2; }; struct RR : R1, R2 { int q() { return z + k1; } U u = 8; int w() { return R1::r + R2::m(); } };
struct V : virtual R { }; struct V1 : V { int m() { return 77; } }; struct V2 : virtual R { int t = 3; }; struct VV : V1, V2 { int n() { return m() + r; } };
struct Mix : A, B { int x = 50; int f() { return x; } int v() override { return 9; } };
template <class T> struct Tm : T, B { int k() { return this->T::x + this->B::x; } };
struct L1 { void a() {} int hid = 1; }; struct L2 : L1 { int hid = 2; }; struct L3 { int z3 = 3; }; struct L4 : L2, L3 { int y() { return hid + z3; } };
struct Op1 { int operator()(int) { return 1; } }; struct Op2 { int operator()(double) { return 2; } }; struct Both : Op1, Op2 { using Op1::operator(); using Op2::operator(); };
int main() {
  C c; RR r; VV v; Mix m; Tm<A> t; L4 l; Both b; C *p = &c;
  std::printf("%d %d %d %d %d\n", c.x, p->f(), c.g(), c.h(), c.only);
  std::printf("%d %d %d %d %d\n", r.z, RR::k1, r.q(), r.w(), (int)r.u);
  std::printf("%d %d %d %d\n", v.m(), v.r, v.n(), v.t);
  std::printf("%d %d %d %d %d %d %d\n", m.x, m.f(), m.v(), t.k(), l.y(), b(1), b(1.5));
}
