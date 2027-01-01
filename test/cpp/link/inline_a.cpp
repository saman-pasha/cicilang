// cicilang 1.6.156: the inline functions and the in-class members of a .cpp file, defined again in inline_b.cpp,
// are one definition in the program (linkonce_odr), as clang++'s; a function over std::string & that this unit
// declares and inline_b.cpp defines takes its Itanium symbol; a noexcept function that inline_b.cpp defines is
// called plain, and one of a condition and an overload set of which one is noexcept by an invoke, their exceptions caught
#include <cstdio>
#include <string>
inline int twice(int x) { return 2 * x; }
constexpr int thrice(int x) { return 3 * x; }
struct P { int k; P(int v) : k(v) {} int get() const { return k; } int add(int d) const { return k + d; } friend int peek(const P &p) { return p.k * 2; } };
struct VB { int v; VB() : v(1) {} };
struct VD : virtual VB { int w; VD() : w(2) {} int sum() const { return v + w; } };
struct VE : VD { int e; VE() : e(3) {} int all() const { return sum() + e; } };
inline int counter() { static int c = 0; return ++c; }
int from_b(int);
int length_of(std::string &s);
int quiet(int) noexcept;
int maybe(int) noexcept(sizeof(int) > 8);
int twin(int) noexcept;
int twin(double);
struct D { int k; ~D() { std::printf("~D %d\n", k); } };
int main() {
  P p(3); D d{9};
  int a = counter(), b = from_b(5), c = counter();
  std::string s("abcd");
  std::printf("%d %d %d %d %d %d %d %d %d\n", twice(4), thrice(2), p.get(), p.add(4), a, b, c, length_of(s), quiet(6));
  int caught = 0;
  try { maybe(1); } catch (int x) { caught += x; }
  try { twin(2.5); } catch (int x) { caught += x; }
  VD vd; VE ve;
  std::printf("caught %d %d %d %d\n", caught + twin(3), peek(p), vd.sum(), ve.all());
  return 0;
}
