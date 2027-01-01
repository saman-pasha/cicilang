// a number that an own pointer points to moved (1.6.214)
#include <utility>
#include <cstdio>
#include <cstring>
struct A { own int *d; own char *s; A() : d(new int[2]), s(new char[4]) { d[0] = 1; d[1] = 2; s[0] = 'x'; s[1] = 0; } ~A() { delete[] d; delete[] s; } void f() { int k = std::move(d[1]); d[0] = std::move(k); char c = std::move(*s); s[1] = std::move(c); s[2] = 0; } };
struct Pt { int x, y; };
static int which(const Pt &) { return 1; } static int which(Pt &&) { return 2; } static int num(const int &) { return 3; } static int num(int &&) { return 4; }
struct B { own Pt *p; own int *n; B() : p(new Pt[2]{{1, 2}, {3, 4}}), n(new int(5)) {} ~B() { delete[] p; delete n; } int f() { return which(std::move(p[1])) * 1000 + which(p[1]) * 100 + num(std::move(*n)) * 10 + num(*n); } };
int main() { B b; std::printf("%d\n", b.f()); A a; a.f(); std::printf("%d %s\n", a.d[0], a.s); own int *p = new int(4); int q = std::move(*p); delete p; std::printf("%d\n", q); return 0; }
