// a list returned by a member function of a deduced result, a pointer or a reference to auto, and a lambda whose result is written
#include <initializer_list>
struct S { auto m(int a) { return { a }; }
  auto &r(int a) { return { a, 1 }; }
  auto *n(int a) { return { 1 }; }
  static auto st() { return { 1, 2 }; } };
struct R { auto m(int a); };
auto R::m(int a) { return { a }; }
template <class T> struct Q { auto m(T a) { return { a }; }
  auto *p(T a) { return { a }; } };
auto &g(int a) { if (a) return { 1 };
  return { 2 }; }
int main() { auto l = [](int a) -> auto * { return { a }; };
  auto k = [](int a) -> auto { if (a) return { a }; return { 1 }; }; return 0; }
