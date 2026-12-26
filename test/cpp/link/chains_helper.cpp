#include "chains.h"
A::A(int x) : a(x) { printf("A%d,%d ", x, f()); } A::~A() { printf("~A%d ", f()); } int A::f() { return 1; } B::B(int x) : A(x + 100), b(x) { printf("B%d,%d ", x, f()); if (x == 9) throw x; } B::~B() { printf("~B%d ", f()); } int B::f() { return 2; } C::C() : A(300), c(4) { printf("C%d ", f()); } int C::f() { return 3; }
D::D(int x) : A(x), B(x + 1), d(x) { printf("D%d ", f()); } int D::f() { return 4; } M::M(int x) : A(x + 50), B(x + 60), m(x) { printf("M%d ", f()); } int M::f() { return 5; }
int um() { M m(1); return m.a * 1000 + m.b; } int ud() { D d(2); return d.a * 1000 + d.b; }
N::N(int x) : A(x + 1), B(x + 2), M(x + 3), n(x) { printf("N%d ", f()); if (x == 5) throw x; }
