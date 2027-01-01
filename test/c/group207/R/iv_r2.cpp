#include <cstdio>
#include <compare>
#include <string>
namespace n1 {
struct R { int k; operator bool() const { return k > 0; } }; R f() { return R{1}; }
int go() { const bool &d = f(); std::printf("%d\n", d); return 0; }
}
namespace n2 {
struct R { int k; operator bool() const { return k > 0; } }; R f() { return R{1}; }
int go() { const bool &e = R{1}; std::printf("%d\n", e); return 0; }
}
namespace n3 {
struct R { int k; operator bool() const { return k > 0; } }; R f() { return R{1}; }
int go() { R r{2}; const bool &g = r; std::printf("%d\n", g); return 0; }
}
namespace n4 {
struct R { int k; operator int() const { return k; } };
int go() { R r{2}; const int &g = r; const int &h = R{3}; std::printf("%d %d\n", g, h); return 0; }
}
namespace n5 {
struct R { int k; operator bool() const { return k > 0; } }; R f() { return R{1}; }
int g() { const bool &d = f(); return d; }
int go() { bool e = f(); std::printf("%d %d\n", g(), e); return 0; }
}
namespace n6 {
struct R { int k; operator bool() const { return k > 0; } }; struct V { R f() { return R{5}; } R a[2]{{1}, {2}}; R &operator[](int i) { return a[i]; } };
int go() { V v; const bool &d = v.f(); std::printf("%d\n", d); return 0; }
}
namespace n7 {
struct R { int k; operator bool() const { return k > 0; } }; struct V { R operator[](int i) { return R{i}; } };
int go() { V v; const bool &d = v[1]; std::printf("%d\n", d); return 0; }
}
namespace n8 {
struct R { int k; operator bool() const { return k > 0; } }; struct V { R operator[](int i) { return R{i}; } };
int go() { V v; bool &&d = v[1]; std::printf("%d\n", d); return 0; }
}
namespace n9 {
struct A { A(int x) : v(x) { } ~A(); int v; int get() const; template <class T> int t(T x); operator int() const; A &operator+=(int); };
class B { int p = 3; friend A::A(int); friend A::~A(); friend int A::get() const; template <class T> friend int A::t(T); friend A::operator int() const; friend A &A::operator+=(int); friend class A; };
B gb;
A::~A() { v = gb.p; }
int A::get() const { return gb.p; }
template <class T> int A::t(T x) { return gb.p + x; }
A::operator int() const { return gb.p * 2; }
A &A::operator+=(int k) { v += k * gb.p; return *this; }
namespace n { class C; int peek(const C &); class C { int q = 5; friend int peek(const C &); }; int peek(const C &c) { return c.q; } }
int go() { A a(1); a += 2; return a.v + a.get() + a.t(4) + (int)a + n::peek(n::C()); }
}
namespace n10 {
enum class E { A, B = 7 }; enum F { X = 2 };
template <int N> struct S { static const int v = N; };
template <E e> struct T { static const int v = (int)e; };
template <auto A> struct U { static const int v = (int)A; };
template <F f> struct W { static const int v = f; };
template <unsigned char C> struct V { static const int v = C; };
template <class T, T V0> struct IC { static constexpr T value = V0; };
struct C { constexpr operator int() const { return 9; } };
int go() { int a = int((1, 2)); double d = double(3); unsigned u = unsigned(4);
  std::printf("%d %d %d %d %d %d %d %d %d %d %g %u\n", S<(int)E::B>::v, T<E::B>::v, U<E::B>::v, W<X>::v, S<X>::v, V<'a'>::v, (int)IC<E, E::B>::value, S<C{}>::v, S<static_cast<int>(E::B) + 1>::v, a, d, u); return 0; }
}
namespace n11 {
struct R { int k; operator bool() const { return k > 0; } operator int() const { return k; } }; struct V { R operator[](int i) { return R{i}; } R f() { return R{5}; } };
int g(const bool &b) { return b; }
int go() { V v; const bool &d = v[1]; bool &&e = v[0]; const int &i = v.f(); int &&j = v[3]; const int &k = R{4}; R r{6}; const int &l = r; std::printf("%d %d %d %d %d %d %d\n", d, e, i, j, k, l, g(v[2])); return 0; }
}
namespace n12 {
struct R { int k; operator int() const { return k; } operator double() const { return k + 0.5; } };
struct S { int k; operator const int &() const { return k; } };
struct T { int k; operator int &() { return k; } };
struct U { int k; explicit operator bool() const { return k; } operator long() const { return k; } };
R f() { return R{1}; } S s1{4}; T t1{5};
int go() { const int &a = f(); const double &b = f(); const int &c = s1; int &d = t1; d = 9; const long &e = U{7}; const int &g = U{8}; double &&h = f(); std::printf("%d %g %d %d %d %ld %d %g\n", a, b, c, d, t1.k, e, g, h); return 0; }
}
namespace n13 {
enum F { B = 2 };
int go() { int a[3]; int *p = a, *q = a + 1; const int *r = a; void *v = a; auto x = p <=> q; auto y = p <=> r; auto z = v <=> p; auto w = 2 <=> B; auto u = 'a' <=> 98; auto t = 1.5 <=> 1; std::printf("%d %d %d %d %d %d %d\n", x < 0, y == 0, z == 0, w == 0, u < 0, t > 0, (p <=> a) == 0); return 0; }
}
namespace n14 {
struct V { int a, b; auto operator<=>(const V &) const = default; };
struct W { int k; std::weak_ordering operator<=>(const W &o) const { return k <=> o.k; } bool operator==(const W &o) const { return (*this <=> o) == 0; } };
int go() { V x{1, 2}, y{1, 3}; W p{1}, q{2}; std::string s = "a", t = "b"; auto c = s <=> t; const int z = 0; std::printf("%d %d %d %d %d %d %d %d\n", (x <=> y) < 0, 0 > (x <=> y), x < y, (p <=> q) != 0, p == q, c < 0, (1.5 <=> 2.5) == std::partial_ordering::less, std::is_lt(x <=> y)); return (x <=> y) == 0; }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
  printf(" = %d\n", n6::go());
  printf(" = %d\n", n7::go());
  printf(" = %d\n", n8::go());
  printf(" = %d\n", n9::go());
  printf(" = %d\n", n10::go());
  printf(" = %d\n", n11::go());
  printf(" = %d\n", n12::go());
  printf(" = %d\n", n13::go());
  printf(" = %d\n", n14::go());
}
