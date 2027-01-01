#include <cstdio>
#include <utility>
template <class T> int f(T a, T b); template <class T> int f(T a, T b) { return 1; } int f(double, int) { return 2; }
template <class T> void sw(T &a, T &b); struct S { int s; }; void sw(S &a, S &b) { int t = a.s; a.s = b.s; b.s = t; } template <class T> void sw(T &a, T &b) { T t = a; a = b; b = t; }
struct M { template <class T> int g(T, int); int g(char, char) { return 2; } }; template <class T> int M::g(T, int) { return 3; }
int main() { using std::swap; int a = 1, b = 2; swap(a, b); S s{3}, t{4}; sw(s, t); sw(a, b); swap(s, t); M m; printf("%d %d %d %d %d %d %d\n", f(1, 2), f(1.5, 2), a, b, s.s, m.g('a', 1), m.g('a', 'b')); }
