#include <initializer_list>
#include <cstdio>
struct T { int v; T(int x) : v(x) { printf("T%d ", x); } T(const T &o) : v(o.v) { printf("C%d ", v); } ~T() { printf("~%d ", v); } int g() { return v; } int g() const { return v + 100; } };
int kind(int &) { return 1; } int kind(const int &) { return 2; } int kind2(T &) { return 1; } int kind2(const T &) { return 2; }
struct S { static constexpr auto k2{ 1 }; static constexpr auto k3 = { 1, 2, 3 }; };
int main() { auto &&r = { 1, 2 }; const auto &c = { 1, 2, 3 }; decltype(auto) e{ 1 }; int s = 0; for (int x : r) s += x; for (int x : c) s += x; printf("%d %zu %zu %d\n", s, r.size(), c.size(), e);
    for (auto &x : { 1, 2 }) printf("%d%d ", x, kind(x)); for (auto x : { 1, 2 }) { x++; printf("%d%d ", x, kind(x)); } for (auto &&x : { 5L }) printf("%ld ", x); for (const char *p : { "a", "bc" }) printf("%s ", p); puts("");
    for (auto &t : { T(1), T(2) }) printf("[%d %d] ", t.g(), kind2(t)); puts(""); for (T t : { T(3) }) printf("[%d %d] ", t.g(), kind2(t)); puts(""); for (const T &t : { 4, 5 }) printf("<%d> ", t.v); puts("");
    int a = 1, b = 2; for (int *p : { &a, &b }) *p += 10; for (auto p : { &a, &b }) *p += 10; printf("%d %d %d %zu\n", a, b, S::k2, S::k3.size()); for (int x : { a, b, a + b }) { if (x == 22) continue; printf("%d ", x); } puts(""); return 0; }
