extern "C" int printf(const char *, ...);
enum class E { a, b }; enum K { k0 = 3 };
struct V { int x; V(int a) : x(a) {} operator int() const { return x; } };
struct S { int s; S(int *p) : s(1) {} S(long v) : s(2) {} S(const char *p, int k = 0) : s(3) {} };
int h(int *p) { return p ? *p : -1; }
int g(double d) { return (int) (d * 2); }
int e(E x) { return (int) x; }
int k(K x) { return x; }
int c(const int &r) { return r + 1; }
int r(int &&r) { return r + 2; }
int f(int (*p)(double)) { return p ? p(1.5) : 0; }
int f1(bool b) { return b; }
int v(const void *p) { return p != 0; }
int o(int) { return 1; } int o(const char *) { return 2; } int o(double) { return 3; }
struct M { int m(int *p) { return p ? 4 : 5; } static int s(char c) { return c; } int q(const char *) { return 6; } int q(int) { return 7; } };
template <class T> int t(T a, int *p) { return p ? 8 : 9; }
int main() {
  int i = 5; V w(6); M m; char ch = 'x'; int arr[3] = {7, 8, 9};
  printf("%d %d %d %d\n", h({&i}), h({0}), h({nullptr}), h({arr}));
  printf("%d %d %d %d\n", g({1.5}), g({i + 0.0}), e({E::b}), k({k0}));
  printf("%d %d %d %d %d\n", c({i}), c({w}), r({3}), f({g}), f({&g}));
  printf("%d %d %d\n", f1({true}), v({&i}), v({"a"}));
  printf("%d %d %d\n", o({1}), o({"a"}), o({1.0}));
  printf("%d %d %d %d %d %d\n", m.m({&i}), m.m({0}), M::s({'a'}), M::s({ch}), m.q({"s"}), m.q({4}));
  printf("%d %d\n", t(1, {&i}), t(1, {nullptr}));
  S a({&i}), b({3L}), d({"x"}), z{{&i}}; printf("%d %d %d %d\n", a.s, b.s, d.s, z.s);
  return 0;
}
