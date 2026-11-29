// lambdathis.cpp (1.6.69): what the rule of a lambda that captured no `this' keeps in nested lambdas and generic ones: an
// inner lambda that captures `this', by name or by a default, in an outer one that did; an inner one that captures nothing
// and names no member; a generic lambda that captured `this' and calls a member, an inner one too; a static member's own
// lambdas, one with a default capture that names no member
#include <cstdio>
struct S {
  int m = 1;
  int g() const { return m + 10; }
  static int st() { return 7; }
  int a() { auto l = [this]() { auto k = [&]() { return m; }; return k(); }; return l(); }
  int b() { auto l = [&]() { auto k = [&]() { return m + g(); }; return k(); }; return l(); }
  int c() { auto l = [this]() { auto k = [this]() { return g(); }; return k(); }; return l(); }
  int d() { auto l = [=]() { auto k = [=]() { return m * 3; }; return k(); }; return l(); }
  int e() { auto l = [this](auto x) { return x + g(); }; return l(2); }
  int f() { auto l = []() { auto k = [](int y) { return y + st(); }; return k(1); }; return l(); }
  static int h() { auto l = []() { auto k = []() { return st(); }; return k(); }; return l(); }
  int i() { auto l = [this]() { return [](auto z) { return z * 2; }(m); }; return l(); }
  int j() { auto l = [this]() { auto k = [this](auto x) { return x + m; }; return k(5); }; return l(); }
  static int k() { int n = 4; auto l = [&]() { return n + st(); }; return l(); }
};
int main() { S s; std::printf("%d %d %d %d %d %d %d %d %d %d\n", s.a(), s.b(), s.c(), s.d(), s.e(), s.f(), S::h(), s.i(), s.j(), S::k()); return 0; }
