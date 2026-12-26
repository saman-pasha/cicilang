#include <cstdio>
struct A { enum Ver { X, Y }; typedef long L; protected: int q; public: A() : q(4) {} };
struct M : A { int m; };
struct O : M { struct I { Ver v; int f(Ver, L); }; O(L, Ver = X); ~O(); static Ver sv; Ver (*fp)(L); auto t(L) -> Ver; operator int() const; explicit operator bool() const; int operator[](Ver) const; };
int O::I::f(Ver a, L b) { v = a; return (int)b + v; }
O::O(L l, Ver v) : fp(nullptr) { m = (int)l + v; }
O::~O() { std::printf("~%d\n", m); }
O::Ver O::sv = Y;
auto O::t(L z) -> Ver { return z > q ? Y : X; }
O::operator int() const { return m + q; }
O::operator bool() const { if (q == 4) return m != 0; return false; }
int O::operator[](Ver v) const { return v + q + m; }
int main() { O o(3, A::Y); O::I i; std::printf("%d %d %d %d %d %d\n", i.f(A::Y, 5), o.t(2), o.t(9), (int)o, o ? 1 : 0, o[O::Y]); return O::sv - 1; }
