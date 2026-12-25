#include <type_traits>
#include <string_view>
int f(int); 
template <int N> struct K { static constexpr int v = N; static constexpr int w = v + 1; static constexpr int g() { return 3; } int h() { static_assert(g() == 3); return g(); } };
struct A { static constexpr int n = 3; int a[n]; static constexpr int k = sizeof(a); static constexpr auto s = std::string_view("ab"); static_assert(k == 12); static_assert(std::is_same<int, int>::value);
  struct I { static constexpr int q() { return 4; } }; int z = I::q(); static constexpr int m(int x = I::q()) { return x; } int y = m(); enum { E = K<3>::v, F = K<4>::g() }; int bits : K<2>::w; };
constexpr int gg(int a) { return a; } struct B { static constexpr int f = gg(3); static const int e = gg(4); int b : gg(2); static int f2(); static inline int st = f2(); int c = f2(); };
int B::f2() { return 9; }
struct D { static constexpr int f() { return 1; } static const int z; int arr[sizeof(f())]; decltype(f()) d; static constexpr bool nx = noexcept(f()); static constexpr int al = alignof(decltype(f())); }; const int D::z = f();
struct L { int f() { struct M { static constexpr int g() { return 2; } int h() { constexpr int r = g(); return r; } }; constexpr int u = M::g(); return u + M().h(); } };
struct P { constexpr P(int a) : x(a) {} int x; }; struct Q { static constexpr P p = P(3); static constexpr P r{4}; static constexpr int s = p.x; };
struct R { struct S { int k; constexpr S(int j) : k(j) {} }; static const S t; S u = S(4); static inline const S v{5}; }; const R::S R::t = R::S(6);
int main() { return K<5>().h() - 3 + A().z - 4 + A().y - 4 + B::st - 9 + D::z - 1 + L().f() - 4 + Q::s - 3 + R::t.k + R::v.k + R().u.k - 15 + A::F - 3; }
