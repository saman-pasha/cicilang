#include <cstdio>
__attribute__((nothrow)) void f(); void g(); void f() {} void g() {}
void h() __attribute__((nothrow)); [[gnu::nothrow]] int k(int) { return 1; } __attribute__((nothrow)) int k2(int) { return 1; }
struct S { __attribute__((nothrow)) int m() { return 1; } int n() const __attribute__((nothrow)); int o(); [[gnu::nothrow]] static int p() { return 1; } __attribute__((nothrow)) S() {} virtual int q() __attribute__((nothrow)) { return 1; } int r() const __attribute__((nothrow)) { return 2; } };
template <class T> __attribute__((nothrow)) T tf(T a) { return a; }
extern "C" int cf(int) __attribute__((nothrow));
int S::n() const { return 1; } int S::o() { return 1; } void h() {}
__attribute__((nothrow)) void ov(int) {} void ov(double) {}
int main() { S s; printf("%d %d %d %d %d\n", noexcept(f()), noexcept(g()), noexcept(h()), noexcept(k(1)), noexcept(k2(1)));
  printf("%d %d %d %d %d %d %d\n", noexcept(s.m()), noexcept(s.n()), noexcept(s.o()), noexcept(S::p()), noexcept(S()), noexcept(s.q()), noexcept(s.r()));
  printf("%d %d %d %d\n", noexcept(tf(1)), noexcept(cf(1)), noexcept(ov(1)), noexcept(ov(1.0))); }
