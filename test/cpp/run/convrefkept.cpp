#include <cstdio>
struct C { int c; C() : c(0) {} C(int x) : c(x) {} };
struct D { int d; template <class T> operator T() const { return T(d * 3); } };
struct B { operator C() const { return C(4); } };
struct E : B { int e; };
int main() { D d{5}; const C &r = d; E e{}; const C &s = e; std::printf("%d %d\n", r.c, s.c); return 0; }
