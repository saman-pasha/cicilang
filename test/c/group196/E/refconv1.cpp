#include <functional>
extern "C" int printf(const char *, ...);
struct A { int &r; operator int &() const { return r; } }; struct B { const double d; operator const double &() const { return d; } }; struct C : A { }; enum E { e1 = 4 }; struct D { E e; operator E &() { return e; } };
int main() { int x = 4; std::reference_wrapper<int> r(x); A a{x}; B b{2.5}; C c{{x}}; D d{e1}; int y = 6; std::reference_wrapper<const int> k = std::cref(y);
  printf("%d %d %d %d %d\n", r + 3, 3 - a, a * a, r + a, c + r); printf("%g %g %d %d %d\n", b + 1, b * a, d + 1, r < k, -a); printf("%d %d %d %d\n", ~r, r << 1, k % 4, r == 4 && k); r.get()++; printf("%d %d\n", x, r + x); }
