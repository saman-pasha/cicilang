#include <string>
extern "C" int printf(const char *, ...);
struct St { int b; St(int k) : b(k) {} St(const St &o) : b(o.b + 1) {} ~St() { printf("~%d ", b); } int c() const { return b; } };
template <class T> struct B { int n; friend std::string to_string(const B &b) { return "B" + std::to_string(b.n); } friend St mk(const B &b) { return St(b.n * 10); } };
struct A { int n; friend std::string name(const A &a) { return "A" + std::to_string(a.n); } friend std::string to_string(const A &a) { return "a" + std::to_string(a.n); } friend St one(const A &a) { return a.n; } };
struct C { int n; C() : n(3) {} friend C twice(C c) { c.n *= 2; return c; } C &self() { return *this; } };
int main() {
  B<int> b{1}; A a{2}; C c; std::string s = to_string(a) + name(a); printf("%s %s %s %s\n", to_string(b).c_str(), s.c_str(), name(a).c_str(), std::to_string(7).c_str());
  St x = mk(b), y = one(a); printf("%d %d %d %d\n", x.c(), y.c(), mk(b).c(), one(a).c()); printf("%d %d %d\n", twice(c).n, twice(twice(c)).n, twice(c.self()).self().n);
}
