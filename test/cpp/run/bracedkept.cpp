// what the narrowing of a braced mem-initializer and of a braced functional cast keeps (1.6.79): widening and fitting
// constants, a base, a class member, a delegating constructor and a constexpr one
#include <cstdio>
struct B { int v; B(int x) : v(x) {} };
struct P { int a, b; };
struct D : B {
  long l; int i; unsigned char uc; double d; P p, q;
  D() : B{2}, l{3}, i{'a'}, uc{200}, d{1.5f}, p{1, 2}, q{P{3, 4}} {}
};
struct S { int m; S(int x) : m(x) {} S() : S{7} {} };
struct C { int m; constexpr C(int x) : m{x} {} };
constexpr C cc{4};
static_assert(cc.m == 4, "cc");
static_assert(int{3} == 3, "int{3}");
int arr[int{3}];
int main() {
  D d; S s; int y = int{7}; unsigned u = unsigned{5}; double z = double{3};
  long w = long{'b'};
  std::printf("%d %ld %d %d %.1f %d %d %d %d %d %u %.1f %ld %d\n", d.v, d.l, d.i, d.uc, d.d, d.p.b, d.q.a, s.m, cc.m, y, u, z, w, (int)(sizeof arr / sizeof arr[0]));
  return 0;
}
