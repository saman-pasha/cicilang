#include <cstdio>
#include <array>
constexpr int f(int a) { return a + 1; }
struct S { static constexpr int N = 4; std::array<int, N> a; std::array<char, f(N)> b; static constexpr std::size_t M = f(1); std::array<std::array<short, M>, N> c; };
template <class T> struct V { static constexpr std::size_t n = sizeof(T) * 2; std::array<T, n> a; int size() const { return a.size(); } };
struct Q { enum { cap = f(5) }; std::array<int, cap> d; };
constexpr std::array<int, 3> tab = { 1, 2, 3 }; struct R { int x[tab[2]]; int y[tab.size()]; };
int main() { S s; s.a[3] = 1; s.b[4] = 2; s.c[3][1] = 3; V<int> v; Q q; q.d[5] = 6; printf("%d %d %d %d %d %d\n", (int) sizeof(S), s.a[3] + s.b[4] + s.c[3][1], v.size(), (int) sizeof(Q), q.d[5], (int) sizeof(R)); }
