#include <cstdio>
#include <string>
#include <functional>
#include <memory>
#include <utility>
struct T { int v; T(int x = 0) : v(x) { std::printf("+%d ", v); } T(const T &o) : v(o.v + 10) { std::printf("c%d ", v); } T(T &&o) : v(o.v + 100) { o.v = -1; std::printf("m%d ", v); } ~T() { std::printf("-%d ", v); } };
namespace b6 {
int run() { auto p = std::make_unique<int>(4); auto l = [p = std::move(p)] { return *p; }; auto m = std::move(l); std::printf("%d\n", m()); return 0; }
}
namespace b7 {
int run() { T a(1); auto in = [a] { return a.v; }; auto out = [in] { return in() + 1; }; std::printf("| %d\n", out()); char s[] = "hey"; auto z = [s]() mutable { s[0] = 'H'; return (char)s[0]; }; std::printf("%c%c %zu\n", z(), s[0], sizeof(z)); return 0; }
}
namespace b8 {
int run() { int m2[2][3] = {{1, 2, 3}, {4, 5, 6}}; const int ca[2] = {7, 8}; auto l = [=] { int s = 0; for (auto &r : m2) for (int x : r) s += x; return s + ca[1]; }; m2[1][1] = 100; std::printf("%d %zu\n", l(), sizeof(l)); auto k = [m2, &ca] { return m2[1][2] + ca[0] + (int)(sizeof m2 / sizeof m2[0]); }; std::printf("%d\n", k()); return 0; }
}
namespace b9 {
struct S { int a[3] = {1, 2, 3}; T t{9}; auto f() { return [*this] { return a[1] + t.v; }; } auto g() { return [t = t, this] { return t.v + a[2]; }; } }; int run() { S s; auto l = s.f(); auto m = l; s.a[1] = 70; auto h = s.g(); std::printf("| %d %d %d\n", l(), m(), h()); return 0; }
}
namespace b10 {
int run() { T a(1); auto l = [a](auto x) { return a.v + x; }; auto m = l; std::printf("| %d %d\n", m(1), l(2.5) > 13); auto arr = [a] { return a.v; }; decltype(arr) two[2] = {arr, arr}; std::printf("%d\n", two[1]()); return 0; }
}
int main() { b6::run(); b7::run(); b8::run(); b9::run(); b10::run(); return 0; }
