#include <cstdio>
namespace n1 {
int f(char *, int) { return 1; } int f(const char *, long) { return 2; } int g(char *, int) { return 1; } int g(const char *, ...) { return 2; } int h(char *) { return 1; } int h(bool) { return 2; } int k(char *, long) { return 1; } int k(const char *, int) { return 2; }
template <class T> int m(T *, int) { return 1; } int m(char *, long) { return 2; } int n(const void *, long) { return 1; } int n(char *, int) { return 2; } struct S { S(const char *) {} }; int q(S, long) { return 1; } int q(char *, int) { return 2; }
int go() { char b[3] = "x"; printf("%d %d %d %d %d %d\n", f("a", 1), f("a", 1L), f(b, 1), g("a", 1), g(b, 1), h("a")); printf("%d %d %d %d %d %d\n", k("a", 1), k(b, 1L), m("a", 1), m(b, 1L), n("a", 1), q("a", 1));  return 0; }
}
namespace n2 {
int f(char *) { return 1; } int f(...) { return 2; } int g(char *, const char *) { return 1; } int g(const char *, const char *) { return 2; } int go() { printf("%d %d\n", f("a"), g("a", "b"));  return 0; }
}
namespace n3 {
int f(char *) { return 1; } int go() { return f("a"); }
}
namespace n4 {
struct Q { long v; constexpr explicit Q(long a) : v(a) {} constexpr Q operator-() const { return Q(-v); } constexpr long c() const { return v; } }; constexpr Q s = -Q(4); static_assert(s.c() == -4); static_assert((-Q(4)).c() == -4); int go() {  return 0; }
}
namespace n5 {
struct Q { long v; constexpr explicit Q(long a) : v(a) {} constexpr Q operator-() const { return Q(-v); } constexpr long c() const { return v; } }; constexpr Q t[] = {-Q(4)}; static_assert(t[0].c() == -4); int go() {  return 0; }
}
namespace n6 {
struct Q { long v; constexpr explicit Q(long a) : v(a) {} constexpr long c() const { return v; } friend constexpr Q operator-(Q a) { return Q(-a.v); } }; constexpr Q t[] = {-Q(4)}; static_assert(t[0].c() == -4); int go() {  return 0; }
}
namespace n7 {
struct Q { long v; constexpr explicit Q(long a) : v(a) {} constexpr long c() const { return v; } constexpr Q operator-() const { return Q(-v); } }; struct M { long v; constexpr M(const Q &q) : v(q.c() * 1000) {} constexpr long c() const { return v; } }; constexpr M t[] = {-Q(4)}; static_assert(t[0].c() == -4000); constexpr M u = -Q(4); static_assert(u.c() == -4000); int go() {  return 0; }
}
namespace n8 {
struct Q { long v; constexpr explicit Q(long a) : v(a) {} constexpr long c() const { return v; } constexpr Q operator-() const { return Q(-v); } }; constexpr Q operator""_s(unsigned long long v) { return Q(long(v)); } constexpr Q t[] = {-4_s}; static_assert(t[0].c() == -4); constexpr Q u = -4_s; static_assert(u.c() == -4); int go() {  return 0; }
}
namespace n9 {
template <class T> struct Q { T v; constexpr explicit Q(T a) : v(a) {} constexpr T c() const { return v; } constexpr Q operator-() const { return Q(-v); } template <class U> constexpr Q(const Q<U> &o) : v(o.c() * 1000) {} }; constexpr Q<int> t[] = {-Q<long>(4)}; static_assert(t[0].c() == -4000); constexpr Q<int> u = -Q<long>(4); static_assert(u.c() == -4000); int go() {  return 0; }
}
namespace n10 {
struct Q { long v; constexpr explicit Q(long a) : v(a) {} constexpr long c() const { return v; } constexpr Q operator-() const { return Q(-v); } }; constexpr Q operator""_s(unsigned long long v) { return Q(long(v)); } constexpr Q t[] = {-4_s}; static_assert(t[0].c() == -4); int go() {  return 0; }
}
namespace n11 {
struct Q { long v; constexpr explicit Q(long a) : v(a) {} constexpr long c() const { return v; } constexpr Q operator-() const { return Q(-v); } }; constexpr Q operator""_s(unsigned long long v) { return Q(long(v)); } constexpr Q u = -4_s; int go() {  return 0; }
}
namespace n12 {
struct Q { long v; constexpr explicit Q(long a) : v(a) {} constexpr long c() const { return v; } constexpr Q operator-() const { return Q(-v); } }; constexpr Q f(long v) { return Q(v); } constexpr Q t[] = {-f(4)}; static_assert(t[0].c() == -4); int go() {  return 0; }
}
namespace n13 {
struct Q { long v; constexpr explicit Q(long a) : v(a) {} constexpr long c() const { return v; } constexpr Q operator-() const { return Q(-v); } }; constexpr Q f(long v) { return Q(v); } constexpr Q u = -f(4); int go() {  return 0; }
}
namespace n14 {
struct Q { long v; constexpr explicit Q(long a) : v(a) {} constexpr long c() const { return v; } constexpr Q neg() const { return Q(-v); } }; constexpr Q f(long v) { return Q(v); } constexpr Q u = f(4).neg(); static_assert(u.c() == -4); int go() {  return 0; }
}
namespace n15 {
struct Q { long v; constexpr explicit Q(long a) : v(a) {} constexpr long c() const { return v; } constexpr Q neg() const { return Q(-v); } }; constexpr Q f(long v) { return Q(v); } constexpr Q u[] = {f(4).neg()}; static_assert(u[0].c() == -4); int go() {  return 0; }
}
namespace n16 {
struct Q { long v; constexpr explicit Q(long a) : v(a) {} constexpr long c() const { return v; } constexpr Q operator-() const { return Q(-v); } constexpr Q operator+(Q o) const { return Q(v + o.v); } constexpr bool operator!() const { return !v; } }; constexpr Q f(long v) { return Q(v); } constexpr Q u = f(4) + f(5); static_assert(u.c() == 9); static_assert((-f(4)).c() == -4); static_assert(!f(0)); constexpr bool b = !f(0); static_assert(b); int go() {  return 0; }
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
  return 0;
}
