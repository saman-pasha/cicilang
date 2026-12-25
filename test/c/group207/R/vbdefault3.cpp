// INDIRECT VIRTUAL BASES THAT THEIR CLASSES MAKE (1.6.219)
#include <cstdio>
struct A { int a; A(int x) : a(x) {} A(const A &o) : a(o.a + 1) {} };
struct B : virtual A { B() : A(1) {} B(const B &o) : A(o) {} virtual int f() = 0; };
struct C : B { C() : A(3) {} int f() override { return a; } };
struct N { N() {} N(N &&) {} };
struct P : virtual N { };
struct Q : P { int z = 2; };
int main() { C c; C d = c; Q q; Q r = static_cast<Q &&>(q); std::printf("%d %d %d\n", c.a, d.f(), r.z); return 0; }
