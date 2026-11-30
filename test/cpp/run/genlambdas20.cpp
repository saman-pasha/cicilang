// Generic lambdas in a member function (1.6.71): one that captures this, one that names no member, a sizeof of a member in
// one that captured nothing, default captures, a lambda in an alias's decltype, and a member template's; an instance asked by
// an outer lambda's result deduction is walked evaluated, where it read a member through a null object
#include <cstdio>
struct S { int m = 1; long n = 2;
  int a() { auto o = [this] { auto k = [this](auto x) { return x + m; }; return k(1); }; return o(); }
  int b() { auto o = [this] { auto k = [](auto x) { return x * 2; }; return k(m); }; return o(); }
  int c() { auto o = [] { auto k = [](auto x) { return x + (int)sizeof(m); }; return k(1); }; return o(); }
  int d() { auto o = [&] { auto k = [&](auto x) { return x + m + (int)n; }; return k(3); }; return o(); }
  int e() { auto o = [=] { using T = decltype([this] { return m; }); return (int)sizeof(T) + m; }; return o(); }
  template <class T> int f(T t) { auto k = [this](auto x) { return x + m; }; return k(t); } };
int main() { S s; std::printf("%d %d %d %d %d %d\n", s.a(), s.b(), s.c(), s.d(), s.e(), s.f(4)); return 0; }
