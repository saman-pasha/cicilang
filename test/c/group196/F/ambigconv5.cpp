#include <cstdio>
#include <string>
struct X { int v; X(int x) : v(x) {} };
struct D : X { using X::X; };
struct Z { int v; explicit Z(int x) : v(x) {} };
struct S { operator D() const { return D(7); } };
struct P { const char *s; P(const char *t) : s(t) {} };
int f(const X &) { return 1; }
int f(const Z &) { return 2; }
int g(const X &) { return 1; }
int g(const D &) { return 2; }
int h(const X &) { return 1; }
int h(long) { return 2; }
int k(const X &) { return 1; }
int k(const P &) { return 2; }
int m(const X &, int) { return 1; }
int m(const X &, long) { return 2; }
int n(const std::string &) { return 1; }
int n(const X &) { return 2; }
struct V { V(...) {} };
int e(const X &) { return 1; }
int e(...) { return 2; }
int main() {
  D d(3); X x(2); S s; Z z(1);
  printf("%d %d %d %d %d\n", f(3), f(z), g(d), g(x), h(3));
  printf("%d %d %d %d %d\n", k(3), k("a"), m(1, 2), m(1, 2L), g(s));
  printf("%d %d %d\n", n("abc"), n(4), e(5));
}
