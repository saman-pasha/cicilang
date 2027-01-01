// What the rule of an integer for an enumeration's place keeps in C++ (1.6.106): an enumerator of the place's enumeration,
// a conditional and a comma of them, the casts, a value-initialization in braces, a global's item in braces and in
// parentheses, a member's initializer, a member function's argument, an overload of an integer beside one of the
// enumeration; and the values of an enum with no written type and no negative value, an unsigned int, a bit-field of it
// read with no sign, promoted to an int as C++ promotes it; and a pseudo-destructor call over an int, which is void.
#include <stdio.h>
enum U { big = 5, two = 2 };
enum class Sc { a = 1, b = 2 };
U f(int c) { U x = big; U y = c ? big : two; U z = (c, two); U w = (U) 3; U v = U(4); U u{}; U t = static_cast<U>(c); x = y; x = z; if (c > 5) return c ? x : z; return u; }
U g0{}; U g1 = {}; U g2{big}; U g3(two); Sc gs{};
struct M { U m; Sc s; U d = two; M() : m(big), s(Sc::b) {} int take(U k) { return k + m; } };
int h(U u) { return u; }
int h(long l) { return 2; }
U r() { return big; }
int kept() { U a = f(1); Sc s = Sc::a; s = Sc(2); U arr[2] = {big, two}; M mm; U q = r(); q = big; Sc t{}; return (int) a + (int) s + arr[0] + mm.m + mm.take(two) + h(1) + h(big) + q + (int) t + g0 + g1 + g2 + g3 + (int) gs + mm.d - 41; }
enum N { neg = -3, pos = 3 };
struct VA { U u : 3; N n : 3; };
int values(void) {
  int mo = -1;
  enum U e = big; enum N m = pos; struct VA a = {};
  a.u = (U) 6; a.n = (N) 3;
  printf("%d %d %d %d\n", e > mo, m > mo, (int) a.u, (int) a.n);
  printf("%ld %ld %d\n", (long) (enum U) -1, (long) (e - 6), (e - 6) / 2 > 0);
  printf("%d %d\n", a.u > mo, a.u - 7 < 0);
  return 0;
}
template <class T> int clear(T *b, T *e) { int n = 0; while (e != b) { (--e)->~T(); ++n; } return n; }
int main() {
  int a[3] = {1, 2, 3};
  printf("%d %d\n", kept(), clear(a, a + 3));
  return values();
}
