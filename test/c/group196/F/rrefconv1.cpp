#include <cstdio>
struct T { int v; T(int x = 0) : v(x) {} }; struct U { operator T() const { return T(4); } };
int f(const T &) { return 1; } int f(T &&) { return 2; }
struct S { int m(const T &) { return 3; } int m(T &&) { return 4; } S &operator<<(const T &) { std::printf("c "); return *this; } S &operator<<(T &&) { std::printf("r "); return *this; } S(const T &) { std::printf("Sc "); } S(T &&) { std::printf("Sr "); } S() {} };
template <class X> int g(X, const T &) { return 5; } template <class X> int g(X, T &&) { return 6; }
int main() { T t; U u; S s; std::printf("%d %d %d %d\n", f(11), f(t), f(T(1)), f(u)); std::printf("%d %d %d\n", s.m(11), s.m(t), s.m(u)); s << 5; s << t; S a(5), b(t), c(u); S d{5}; std::printf("%d %d\n", g(1, 11), g(1, t)); return 0; }
