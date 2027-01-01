struct O { struct I; struct J { int j; }; int q; I *p; O() : q(7), p(nullptr) {} ~O(); static int n; };
int O::n = 0;
struct O::I { O o; J k; int v() const { return o.q; } };
O::~O() { n++; }
namespace z { class A { int a; public: A() : a(4) {} struct B; class C; int get() const { return a; } }; struct A::B : A { int w; B() : w(get()) {} }; class A::C { A m[2]; public: int s() const { return m[1].get() + m[0].a; } }; }
int main() { { O::I i; i.k.j = 1; if (i.v() != 7) return 1; } if (O::n != 1) return 2; z::A::B b; z::A::C c; return b.w + c.s() - 12; }
