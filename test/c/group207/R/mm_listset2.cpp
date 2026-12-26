#include <cstddef>
struct S { int s = 2; S() {} S(int x) : s(x) {} };
struct D : S { int d = 3; };
struct A { int x, y; };
void f8(A);
void f8(const S &);
void f8(D);
void f23(std::nullptr_t);
void f23(S *);
template <class T> void f11(double, T &&);
void f11(S &, int);
void f12(D);
void f12(S *);
int main() {
  f8({1, 2});
  f23(0);
  f23(nullptr);
  f11({1, 2}, 1);
  f12({1, 2, 3});
  f12({1, 2});
  f23({0});
  f23({});
}
