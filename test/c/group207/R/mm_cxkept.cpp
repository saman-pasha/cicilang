#include <array>
#include <string_view>
#define CX constexpr
#define CONSTANT static constexpr
struct A { int a, b; constexpr int s() const { return a + b; } }; CX int e[3] = {1, 2, 3}; CONSTANT A xg = {1, 2}; static constexpr A as[] = {{1, 2}, {3, 4}};
constexpr struct P { int x; } pp = {5}; constexpr const A *pa = &as[1]; constexpr const A *pb = as; constexpr const int *pi = &as[1].b;
constexpr std::array<int, 3> ar = {4, 5, 6}; constexpr std::string_view sv = "abc"; constexpr const char *const names[] = {"ab", "cd"};
namespace n { constexpr int z[2] = {8, 9}; inline constexpr A w{3, 4}; struct S { static constexpr int t[2] = {1, 2}; static constexpr A q{7, 8}; static constexpr int f() { return t[1] + q.b; } }; }
using namespace n;
constexpr int k1 = e[1] + xg.b + as[1].a + pp.x + pa->b + pb[1].a + *pi + (*pa).a;
constexpr int k2 = ar[1] + sv[1] + names[1][0] + *names[0] + z[1] + w.b + n::z[0] + S::t[1] + S::f() + S::q.a;
constexpr int k3 = xg.s() + pa->s() + as[0].s();
template <class T> constexpr T tbl[2] = {T(1), T(2)}; constexpr int k4 = tbl<int>[1];
template <int N> struct F { static constexpr int a[2] = {N, N + 1}; static constexpr int v = a[1]; static const int u = e[N]; }; constexpr int k5 = F<2>::v + F<1>::u;
int main() { constexpr int l[2] = {1, 2}; static constexpr A m = {3, 4}; constexpr const A *pm = &m; constexpr int r = l[1] + m.b + pm->a; int q[l[1]] = {}; switch (r) { case xg.b: return 1; } const int d[2] = {1, 2}; const int nn = d[1]; static_assert(l[0] == 1 && m.a == 3);
  return (k1 + k2 + k3 + k4 + k5 + r + nn + (int)sizeof q) & 63; }
