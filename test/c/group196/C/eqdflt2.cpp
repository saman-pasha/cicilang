#include <compare>
extern "C" int printf(const char *, ...);
constexpr int two() { return 2; } struct In { int a[2]; bool operator==(const In &) const = default; };
struct A { static constexpr int N = 2, M = N + 1; static inline int cnt = 0; static int ext; int v[M]; In in[N]; char c; bool operator==(const A &) const = default; }; int A::ext = 3;
struct B { int v[two()]; int w; bool operator==(const B &) const = default; };
template <class T, unsigned N> struct C { static constexpr unsigned size = N * 2; T d[size][N]; auto operator<=>(const C &) const = default; };
int main() { A a{{1, 2, 3}, {{{4, 5}}, {{6, 7}}}, 'x'}, b = a; printf("%d ", a == b); b.in[1].a[1] = 8; printf("%d ", a == b); b = a; b.v[2] = 0; printf("%d\n", a != b); B p{{1, 2}, 3}, q = p; printf("%d ", p == q); q.v[1] = 9; printf("%d\n", p == q); C<int, 2> x{}, y{}; printf("%d ", x == y); y.d[3][1] = 1; printf("%d %d %d\n", x == y, x < y, y > x); }
