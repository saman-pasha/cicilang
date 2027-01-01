int g(int &); struct B { B(int) {} };
struct S { int a, b, c; int *p; double d;
  S() : a(b), b(1), c(a + b), p(0), d(c) {}
  S(int b) : a(b), b(b), c(this->d ? 1 : 2) {}
  S(long) : a(g(b)), b(0), c(-c), d(*p) {}
  int d_; };
struct D : B { int x; int y = 3; D() : B(x), x(y) {} D(int k) : B(k), x(k + y), y(x) {} };
template <class T> struct TT { T a; T b; TT() : a(b), b() {} };
int main() { S s, t(1), u(2L); D d, e(1); return s.a + t.b + u.c + d.x + e.y; }
