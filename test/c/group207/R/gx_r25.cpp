extern "C" int printf(const char *, ...);
#include <string_view>
#include <array>
#include <optional>
constexpr int sq(int x) { return x * x; } struct P { int a; double b; constexpr P(int x) : a(x), b(x * 0.5) {} constexpr int sum() const { return a + (int)b; } };
struct U { static constexpr int (*pf)(int) = &sq; static constexpr int r = (*pf)(3) + pf(1); static constexpr std::string_view names[] = {"a", "bb", "ccc"}; static constexpr std::size_t n = std::size(names), l = names[2].size(); static constexpr std::array arr{3, 1, 2}; static constexpr int f = arr[2]; static constexpr P p = 5; static constexpr int s = p.sum(); static constexpr std::optional<int> o = 7; static constexpr int v = o.value_or(1) + *o; static constexpr auto *pp = &p; static constexpr std::string_view sv{"char"}; static constexpr auto len = sv.size(); };
template <class T> struct L { static constexpr T one = T{1}; static constexpr T two = one + one; static constexpr T h = T(1) / 2; static constexpr int k = h > 0 ? 1 : 2; };
struct B { static constexpr int tab[] = {4, 5, 6}; static constexpr const char *nm = "xyz"; }; struct D : B { static constexpr int a1 = tab[1]; static constexpr char c = nm[1]; int w[a1]; };
int main() { char a[U::r], b[U::l + 1]; printf("%d %d %d %d %d %d %d %d %d %d\n", U::r, (int)U::n, (int)U::l, U::f, U::s, U::v, U::pp->a, (int)U::len, (int)sizeof a, (int)sizeof b);
  printf("%g %g %g %d %d %g\n", L<double>::two, L<float>::one, L<double>::h, L<double>::k, L<int>::k, (double)L<int>::h); printf("%d %c %d %d\n", D::a1, D::c, (int)sizeof(D), U::names[1].data()[1]); const double *q = &L<double>::two; const int *z = &U::s; printf("%g %d %s %.*s\n", *q, *z, D::nm, (int)U::sv.size(), U::sv.data()); return 0; }
