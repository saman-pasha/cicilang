struct A { int x; void f(); static int s; }; struct B { int x; void f(); static int s; enum { e }; typedef int T; }; struct C : A, B { int g() { return x; } void h() { f(); } };
struct R { int r; void m(); static int z; typedef int U; }; struct R1 : R {}; struct R2 : R {}; struct RR : R1, R2 { int k() { return r; } void n() { m(); } int q() { return z; } U u; };
int t1(C &c) { return c.x; }
void t2(C *c) { c->f(); }
int t3(RR &r) { return r.r; }
void t4(RR *r) { r->m(); }
int t5(RR &r) { return r.z + r.R1::r; }
int t6() { return C::s; }
int C::*pm = &C::x;
struct Hide : A, B { int x; void f(); int y() { return x; } }; int t7(Hide &h) { h.f(); return h.x; }
struct V1 : virtual R {}; struct V2 : virtual R {}; struct VV : V1, V2 {}; int t8(VV &v) { v.m(); return v.r; }
struct Us : A, B { using A::x; using A::f; }; int t9(Us &h) { h.f(); return h.x; }
