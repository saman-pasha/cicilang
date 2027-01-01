extern "C" int printf(const char *, ...);
#define EI(c, m) __attribute__((enable_if(c, m)))
namespace n { int g(int x) EI(x > 5, "big"); int g(int x) { return 1; } int g(int y) EI(y > 5, "big") { return 2; } int k() { return g(6) * 10 + g(5); } }
int h(int a, int b) EI(a == b, "same") { return 1; }
int h(int a, int b) EI(a == b, "same") EI(b > 3, "gt") { return 2; }
int h(int a, int b) { return 3; }
int s(const char *p, unsigned long n) EI(__builtin_strlen(p) < n, "short") { return 1; }
int s(const char *p, unsigned long n) { return 2; }
int c(int x) EI(__builtin_constant_p(x), "constant") { return 1; }
int c(int x) { return 2; }
struct S { int v; int m(int x) EI(x == 0, "zero") { return v + 100; } int m(int x) { return v + x; } static int t(long q) EI(q < 0, "neg") { return -1; } static int t(long q) { return 1; }
  int cm(int x) const EI(x > 1, "") { return 5; } int cm(int x) const { return 6; } };
int r(int &x) EI(true, "") { return x + 1; }
int r(int &x) { return x; }
int d(double x) EI(x > 1.5, "") { return 1; }
int d(double x) { return 2; }
int only(int x) EI(x > 0, "positive") { return 10 * x; }
static int st(int x) EI(x < 0, "") { return 1; }
static int st(int x) { return 2; }
constexpr int five() { return 5; }
int cx(int x) EI(x == five(), "") { return 1; }
int cx(int x) { return 2; }
int main() {
  constexpr int seven = 7; const int two = 2; int z = 9; S o = {4};
  printf("%d %d %d\n", n::k(), n::g(9), n::g(z));
  printf("%d %d %d\n", h(1, 1), h(4, 4), h(4, 5));
  printf("%d %d %d\n", s("ab", 3), s("abc", 3), s("abc", z));
  printf("%d %d %d\n", c(3), c(z), c(seven));
  printf("%d %d %d %d %d %d\n", o.m(0), o.m(1), S::t(-4), S::t(4), o.cm(two), o.cm(1));
  printf("%d %d %d\n", r(z), d(2.5), d(1.0));
  printf("%d %d %d %d %d\n", only(3), st(-1), st(1), cx(5), cx(6));
}
