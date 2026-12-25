#include <typeinfo>
struct B { virtual ~B() {} }; struct D : B { int d = 1; };
int f(B &b) { int *p = nullptr, r = 0; try { p = new int(1); D &d = dynamic_cast<D &>(b); r = d.d; delete p; } catch (std::bad_cast &e) { return 5; } return r; }
int main() { B b; return f(b); }
