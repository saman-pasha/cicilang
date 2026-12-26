#include <cstdio>
struct A { int f(int k) { return k; } int f(const char *) { return 7; } int d = 3; virtual int v(double) { return 8; } }; struct B : A { int g() { return 1; } };
struct C : B { using B::f; using B::v; using B::g; int f(double) { return 9; } int v(int k) { return k; } int g(int) { return 2; } };
namespace n { template <class T> struct X { T f(T k) { return k + 1; } T w = 4; X() {} explicit X(T *p) : w(*p) {} }; struct Y : X<int> { using X<int>::X; }; }
struct D : n::X<int> { using n::X<int>::f; using n::X<int>::w; int f(const char *) { return 5; } }; struct E : n::Y { using n::Y::f; int f(const char *) { return 6; } };
struct F : virtual A { int h = 1; }; struct G : F { using F::f; int f(double, int) { return 4; } };
int main() { C c; D d; E e; G g; printf("%d %d %d %d %d %d %d\n", c.f(1), c.f("a"), c.f(2.5), c.v(3), c.v(2.5), c.g(), c.g(1)); printf("%d %d %d %d %d %d %d %d\n", d.f(1), d.f("a"), d.w, e.f(1), e.f("a"), g.f(3), g.f("a"), g.f(1.5, 2)); }
