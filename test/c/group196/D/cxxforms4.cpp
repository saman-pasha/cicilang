// what those rules keep (1.6.196)
#include <cstdio>
enum class E : char { X, Y = 3 }; enum class B : bool { no, yes }; struct A { int v; explicit A(int a) : v(a) { } A(const char *s) : v(s[0]) { } A(long, int = 2) : v(7) { } };
struct V { int x; V operator+(V o) const { return V{x + o.x}; } V operator-() const { return V{-x}; } V operator++(int) { V t = *this; x++; return t; } V &operator++() { ++x; return *this; } int operator()(int a, int b = 2) { return a + b; } int operator[](int i) { return i; } V *operator->() { return this; } bool operator!() const { return !x; } int operator*() { return x; } V operator*(int k) { return V{x * k}; } };
V operator+(int a, V b) { return V{a + b.x}; } bool operator==(V a, V b) { return a.x == b.x; } V operator~(V a) { return V{~a.x}; } E operator|(E a, E b) { return static_cast<E>(static_cast<int>(a) | static_cast<int>(b)); }
int d1(int a, int b = 5); int d1(int a = 4, int b); int d1(int a, int b) { return a * 10 + b; } int d1(char c, int b = 1) { return b; }
template <class T> T mx(T a, T b) { return a > b ? a : b; } template <class T> int f(T *, T) { return 1; } template <class T, int N = 2, class U = int> struct W { static int n() { return N + sizeof(U); } }; template <class T, class U> int two(T, U) { return 2; } template <class T> int two(T, T) { return 1; }
template <class... Ts> struct P { static int n() { return sizeof...(Ts); } }; template <int... Ns> int sm() { return (Ns + ... + 0); }
constexpr int sq(int n) { return n * n; } struct K { static constexpr int c = 4; int m[c]; }; constexpr E ce = E::Y; constexpr double cd = 1.5; constexpr int ci = sq(3) + K::c + (int)ce;
struct M1 { }; struct M2 : M1 { int a, b; M2() : M1(), a(1), b(2) { } M2(int) : M2() { a = 5; } };
int main() {
  const int c = 3; int d = 2; int &r = d; unsigned u = 1; int ar[2] = { 1, 2 }; V v{3}; const V w{4};
  A a1(5), a2{6}, a3 = "7", a4 = A(8), a5 = 9L; std::printf("%d %d %d %d %d\n", a1.v, a2.v, a3.v, a4.v, a5.v);
  std::printf("%d %d %d %d %d %d %d\n", (v + w).x, (-w).x, (v++).x, (++v).x, v(1), v[6], v->x); std::printf("%d %d %d %d %d %d\n", !v, *v, (v * 2).x, (1 + w).x, w == V{4}, (~w).x);
  std::printf("%d %d %d %d\n", d1(1), d1(), d1(1, 2), d1('a')); std::printf("%d %d %g %ld %d %d\n", mx(c, d), mx(r, 1), mx<double>(1, 2.5), mx<long>(u, 1), f(&d, c), f(ar, d));
  std::printf("%d %d %d %d %d %d\n", W<int>::n(), W<int, 5>::n(), W<char, 1, char>::n(), two(1, 2), two(1, 'a'), P<>::n() + P<int, char>::n() + sm<1, 2, 3>());
  int e1 = static_cast<int>(E::Y), e2 = (int)E::Y, e3 = int(E::Y); switch (E e = E::Y | E::X; e) { case E::X: e1 = 0; break; case E::Y: e1 += 10; }
  std::printf("%d %d %d %d %d %d\n", e1, e2, e3, E::X < E::Y, E::X == E::Y, B::yes == B(1)); constexpr int lc = c; constexpr int lq = sq(c) + ci; std::printf("%d %d %d %d\n", lc, lq, M2().a, M2(1).a);
  try { try { throw 1; } catch (char) { d = 0; } catch (int i) { throw; } } catch (...) { d = 9; } return d - 9;
}
