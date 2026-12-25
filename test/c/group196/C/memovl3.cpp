// 1.6.214: overloads over the classes that two classes' members' declarations define by one name
struct A { struct S { int v; } s; enum E { a1 = 1 } e; }; struct B { struct S { double v; } s; enum E { b1 = 2 } e; }; union U { struct S { char v; } s; };
int f(A::S x) { return 1; } int f(B::S x) { return 2; } int f(U::S x) { return 3; } int g(A::E) { return 10; } int g(B::E) { return 20; }
struct C { int m(const A::S &) { return 100; } int m(const B::S &) { return 200; } }; template <class T> struct Tr { static const int k = 1; }; template <> struct Tr<A::S> { static const int k = 2; }; template <> struct Tr<B::S> { static const int k = 3; };
int main() { A a{}; B b{}; U u{}; C c; return f(a.s) + f(b.s) + f(u.s) - 6 + g(A::a1) + g(B::b1) - 30 + c.m(a.s) + c.m(b.s) - 300 + Tr<A::S>::k + Tr<B::S>::k + Tr<U::S>::k - 6; }
