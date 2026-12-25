// A literal operator called by its name, unqualified, through a namespace, a using and a pointer (1.6.218): each stopped with cocolog's type_error; and clang++'s warnings of a suffix after
// a space and of a cleanup attribute's qualified function
#include <cstdio>
#include <cstddef>
int operator"" _a(unsigned long long v) { return (int)v; }
double operator""_a(long double v) { return (double)v * 2; }
int operator"" _s(const char *s, std::size_t n) { return (int)n + s[0]; }
int operator""
  _r(const char *s) { return s[0]; }
namespace n { int operator ""  _d(char c) { return c; } }
namespace k { struct S { int v; }; S operator""_k(unsigned long long v) { return S{(int)v}; } }
struct Z { static void bye(int *p) { std::printf("bye %d\n", *p); } };
void bye2(int *p) { std::printf("bye2 %d\n", *p); }
int main() {
  using n::operator""_d; using namespace k;
  std::printf("%d %g %d %d\n", operator""_a(3ull), operator"" _a(1.5L), operator""_s("ab", 2), operator""_r("7"));
  std::printf("%d %d %d\n", n::operator""_d('a'), operator""_d('b'), operator""_k(4).v + k::operator""_k(5).v);
  int (*p)(char) = n::operator""_d; int (*q)(const char *) = &operator""_r;
  std::printf("%d %d %d\n", p('c'), q("8"), 'e'_d + 5_a);
  int a __attribute__((cleanup(Z::bye))) = 1; int b __attribute__((cleanup(bye2))) = 2; int c __attribute__((unused, __cleanup__(::bye2))) = 3;
  return 0;
}
