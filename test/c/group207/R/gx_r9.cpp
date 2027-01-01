#include <numbers>
#include <limits>
#include <ratio>
#include <cstdio>
namespace n1 {
constexpr double half = 1 / 2.0; constexpr int tr = 3 + (half < 1); static_assert(tr == 4, ""); int go() {  return 0; }
}
namespace n2 {
constexpr double half = 0.5; constexpr int tr = 3 + (half < 1); static_assert(tr == 4, ""); int go() {  return 0; }
}
namespace n3 {
constexpr double half = 0.5; constexpr bool tr = half < 1; static_assert(tr, ""); int go() {  return 0; }
}
namespace n4 {
constexpr double half = 0.5; constexpr double tr = half * 2; static_assert(tr == 1, ""); int go() {  return 0; }
}
namespace n5 {
constexpr double half = 0.5; constexpr int tr = (int)3.99 + (half < 1); static_assert(tr == 4, ""); int go() {  return 0; }
}
namespace n6 {
constexpr float half = 0.5f; constexpr int tr = (int)half; const double d = 2.5; constexpr double half2 = half + 1; static_assert(half2 > 1.4, ""); int go() {  return 0; }
}
namespace n7 {
int go() { constexpr double half = 0.5; constexpr int tr = (int)3.99 + (half < 1); static_assert(tr == 4, "");  return 0; }
}
namespace n8 {
namespace n { constexpr double half = 0.5; constexpr int tr = (int)3.99 + (half < 1); static_assert(tr == 4, ""); } int go() {  return 0; }
}
namespace n9 {
constexpr double tau = 2 * std::numbers::pi; static_assert(tau > 6.28, ""); constexpr float big = std::numeric_limits<float>::max() / 2; int go() {  return 0; }
}
namespace n10 {
constexpr double a = 1.5, b = a * 2; constexpr long double c = b + 1.0L, *p = nullptr; static_assert(c == 4, ""); int go() {  return 0; }
}
namespace n11 {
#define K constexpr double
K a = 1.5; K b = a; constexpr auto c = 2.5; constexpr double d = c; inline constexpr double e = 1; constexpr double f = e; static constexpr double g = 2, h = g; int go() {  return 0; }
}
namespace n12 {
static_assert(std::numbers::pi > 3.1, ""); int go() {  return 0; }
}
namespace n13 {
static_assert(2 * std::numbers::pi_v<float> > 3.1f, ""); int go() {  return 0; }
}
namespace n14 {
constexpr int k = std::numeric_limits<int>::max(); static_assert(k > 5, ""); int go() {  return 0; }
}
namespace n15 {
constexpr double k = std::numeric_limits<double>::max(); static_assert(k > 5, ""); int go() {  return 0; }
}
namespace n16 {
constexpr double k = std::numeric_limits<double>::epsilon() * 2; constexpr double m = k; static_assert(m < 5, ""); int go() {  return 0; }
}
namespace n17 {
constexpr double tau = 2 * std::numbers::pi; constexpr double area(double r) { return std::numbers::pi * r * r; } static_assert(area(1) > 3.1, ""); int go() {  return 0; }
}
namespace n18 {
constexpr double area(double r) { return 2 * std::numbers::pi * r * r; } constexpr double a1 = area(2); static_assert(a1 > 25, ""); int go() {  return 0; }
}
namespace n19 {
int go() { constexpr double tau = 2 * std::numbers::pi; static_assert(tau > 6.28, ""); constexpr int k = tau; static_assert(k == 6, ""); int a[k]; return sizeof a / 4 - 6; }
}
namespace n20 {
constexpr double tau = 2 * std::numbers::pi; constexpr int k = tau; int a[k]; int go() { return sizeof a / 4 - 6; }
}
namespace n21 {
constexpr double r = (double)std::ratio<1, 3>::num / std::ratio<1, 3>::den; static_assert(r < 1, ""); int go() {  return 0; }
}
namespace n22 {
constexpr double tau = 2 * std::numbers::pi; constexpr int k = (int)tau; static_assert(k == 6, ""); int go() {  return 0; }
}
namespace n23 {
constexpr double tau = 2 * std::numbers::pi; constexpr int k = tau; static_assert(k == 6, ""); int go() {  return 0; }
}
namespace n24 {
constexpr int k = 2 * std::numbers::pi; static_assert(k == 6, ""); int go() {  return 0; }
}
namespace n25 {
constexpr double f(double x) { return x * 2; } constexpr double tau = f(3.3); constexpr int k = tau; static_assert(k == 6, ""); int a[k]; int go() {  return 0; }
}
namespace n26 {
constexpr double f(double x) { return x * 2; } constexpr int k = f(3.3); static_assert(k == 6, ""); int a[k]; int go() {  return 0; }
}
namespace n27 {
constexpr double f(double x) { return x * 2; } constexpr double tau = f(3.3); enum { A = (int)tau }; int a[(int)tau]; template <int N> struct S { int v[N]; }; S<(int)tau> s; int go() { switch (6) { case (int)tau: return 0; } return sizeof a / 4 + A + sizeof s; }
}
namespace n28 {
template <class T> struct H { T a; static H one; }; template <class T> H<T> H<T>::one = {5}; int go() {  return 0; }
}
namespace n29 {
template <class T> struct H { T a; static H one; static int two; static T three; int f(); static H *p; H g(); typedef int I; I k(); };
template <class T> H<T> H<T>::one = {5};
template <class T> int H<T>::two = 5;
template <class T> T H<T>::three = 5;
template <class T> int H<T>::f() { return 1; }
template <class T> H<T> *H<T>::p = nullptr;
template <class T> H<T> H<T>::g() { return *this; }
template <class T> typename H<T>::I H<T>::k() { return 1; }
int go() {  return 0; }
}
namespace n30 {
template <class T> struct H { T a; static H one; static const H two; H h(H); typedef int I; I k(); };
template <class T> const H<T> H<T>::two = {5};
template <class T> H<T> H<T>::h(H<T> x) { return x; }
template <class T> H<T>::I H<T>::k() { return 1; }
template <class T> H<T> H<T>::one{6};
int go() {  return 0; }
}
namespace n31 {
namespace n { int k(int x) { return x; } int k(long x) { return x * 10; } }
int g(int x) { return x; } int g(long x) { return x * 10; }
struct M { int (*f)(long) = g; int (*k)(int) = &n::k; int (*h)(long) = n::k; int (*j)(int) = &g; };
int (*p)(long) = &n::k; int (*q)(int) = n::k; int (*r[2])(long) = {&n::k, n::k}; M gm; M gn = {&n::k, &n::k, &n::k, g};
void t(int (*a)(long), int (*b)(int)) { std::printf("%d %d ", a(1), b(1)); }
int (*ret(int z))(long) { if (z) return &n::k; return n::k; }
int go() { M m; M o{&n::k}; M s = M{g, n::k}; int (*l)(long) = &n::k; l = n::k; l = &n::k; int (&rr)(int) = n::k; t(&n::k, &n::k); t(n::k, n::k);
  std::printf("%d %d %d %d %d %d %d %d %d\n", m.f(1), m.k(1), m.h(1), m.j(1), p(1), q(1), r[0](1), r[1](1), l(1));
  std::printf("%d %d %d %d %d %d %d %d\n", gm.k(1), gn.f(1), gn.h(1), o.f(1), s.k(1), rr(1), ret(0)(1), ret(1)(1)); int (*y)(int) = static_cast<int (*)(int)>(&n::k); int (*z)(long) = (int (*)(long)) n::k; std::printf("%d %d\n", y(1), z(1)); return 0; }
}
namespace n32 {
namespace n { int k(int); int k(long); int j(int); }
struct M { int (*k)(int) = &n::k; int (*j)(int) = n::j; int (*l)(long) = n::k; int f() { return n::k(1) + n::j(2); } };
namespace n { int j(long); }
int (*z)(int) = n::j;
int go() { int k = 3, j = 4; int (*a)(int) = n::k; int (*b)(int) = &n::j; M m; std::printf("%d %d %d %d %d %d %d %d\n", m.k(1), m.j(1), m.l(1), m.f(), z(1), a(k), b(j), n::j(5L)); return 0; }
int n::k(int x) { return x * 1000; } int n::k(long x) { return x * 100; } int n::j(int x) { return x; } int n::j(long x) { return x * 7; }
}
namespace n33 {
namespace n { int k(int x) { return x + 1; } int k(long x) { return x + 2; } int j(int x) { return x + 3; } template <class T> int t(T x) { return x + 4; } int v = 50; }
struct M { int k(int x) { return x + 100; } int j = 7; int t(int x) { return x + 200; } int v = 9;
  int f() { int (*a)(int) = n::k; int (*b)(int) = &n::j; int (*c)(int) = n::t; int (*d)(int) = &n::t<int>; return a(0) + b(0) + c(0) + d(0) + n::k(0) + n::j(0) + n::t(0) + n::v; }
  int (*x)(int) = n::k; int (*y)(long) = &n::k; int (*z)(int) = n::t; int (*w)(int) = n::j; };
int ap(int (*f)(int)) { return f(0); }
int go() { int k = 3, j = 4, t = 5, v = 6; int (*a)(int) = n::k; int (*b)(int) = &n::j; int (*c)(int) = n::t; int (*d)(int) = &n::t<int>; int (*e)(long) = &n::k; int (&r)(int) = n::k;
  std::printf("%d %d %d %d %d %d %d %d %d %d %d\n", a(k), b(j), c(t), d(v), e(0), r(0), n::k(0), n::k(0L), n::j(0), n::t(0), n::v);
  std::printf("%d %d %d %d\n", ap(n::k), ap(&n::j), ap(n::t), ap(&n::k)); M m; std::printf("%d %d %d %d %d\n", m.f(), m.x(0), m.y(0), m.z(0), m.w(0));
  auto l = [&] { int (*a)(int) = n::k; return a(k) + ap(n::t) + ap(n::j) + n::v; }; std::printf("%d\n", l()); a = n::k; a = &n::j; std::printf("%d %d\n", a(0), a == n::j); int (*arr[])(int) = {n::k, &n::j, n::t}; std::printf("%d\n", arr[0](0) + arr[1](0) + arr[2](0)); return 0; }
}
int main() {
  printf("1: "); printf("= %d\n", n1::go());
  printf("2: "); printf("= %d\n", n2::go());
  printf("3: "); printf("= %d\n", n3::go());
  printf("4: "); printf("= %d\n", n4::go());
  printf("5: "); printf("= %d\n", n5::go());
  printf("6: "); printf("= %d\n", n6::go());
  printf("7: "); printf("= %d\n", n7::go());
  printf("8: "); printf("= %d\n", n8::go());
  printf("9: "); printf("= %d\n", n9::go());
  printf("10: "); printf("= %d\n", n10::go());
  printf("11: "); printf("= %d\n", n11::go());
  printf("12: "); printf("= %d\n", n12::go());
  printf("13: "); printf("= %d\n", n13::go());
  printf("14: "); printf("= %d\n", n14::go());
  printf("15: "); printf("= %d\n", n15::go());
  printf("16: "); printf("= %d\n", n16::go());
  printf("17: "); printf("= %d\n", n17::go());
  printf("18: "); printf("= %d\n", n18::go());
  printf("19: "); printf("= %d\n", n19::go());
  printf("20: "); printf("= %d\n", n20::go());
  printf("21: "); printf("= %d\n", n21::go());
  printf("22: "); printf("= %d\n", n22::go());
  printf("23: "); printf("= %d\n", n23::go());
  printf("24: "); printf("= %d\n", n24::go());
  printf("25: "); printf("= %d\n", n25::go());
  printf("26: "); printf("= %d\n", n26::go());
  printf("27: "); printf("= %d\n", n27::go());
  printf("28: "); printf("= %d\n", n28::go());
  printf("29: "); printf("= %d\n", n29::go());
  printf("30: "); printf("= %d\n", n30::go());
  printf("31: "); printf("= %d\n", n31::go());
  printf("32: "); printf("= %d\n", n32::go());
  printf("33: "); printf("= %d\n", n33::go());
  return 0;
}
