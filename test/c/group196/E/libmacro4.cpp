// the same through typedefs and aliases of a template's instance, the header the program's own (1.6.196)
#include <cstdio>
#include "lkcls2.h"
struct A : lk::iresults { int f() const { return format(3); } int g() const { return print(4); } };
struct B : lk::results<long> { int f() const; }; int B::f() const { return format(5); }
struct C : lk::ideep { int f() const { return clone() + format(2); } };
template<class T> struct H { using type = lk::results<T>; }; struct D : H<int>::type { int f() const { return format(7); } };
int main() { A a; a.v = 2; B b; b.v = 3; C c; c.v = 4; D d; d.v = 6; std::printf("%d %d %d %d %d\n", a.f(), a.g(), b.f(), c.f(), d.f()); }
