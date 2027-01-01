#include <cstdio>
constexpr int f(int a) { return a + 1; }
constexpr int fib(int n) { return n < 2 ? n : fib(n - 1) + fib(n - 2); }
constexpr int g(int n) { int s = 0; for (int i = 0; i < n; i++) { if (i % 2 == 0) s += i; else continue; } int k = 100; while (k > 5) { k--; if (k == 50) break; } switch (n) { case 1: return -1; default: break; } do { s++; } while (s < 3); return s + k; }
constexpr long over(long a) { return a; } constexpr int over(int a) { return a * 2; }
constexpr unsigned u(unsigned a) { return a - 1; }
struct S { char a[fib(7)]; char b[g(6)]; char c[over(3)]; char d[over(3L)]; char e[u(0) > 5 ? 3 : 4]; static_assert(fib(10) == 55, ""); static_assert(g(1) == -1, ""); };
struct U { int k; constexpr U(int a) : k(a) { } constexpr int m() const { return k + 1; } }; constexpr U uu(4);
constexpr int h(U x) { return x.m(); }
struct W { char a[h(uu)]; char b[U(6).m()]; char c[h(U(1))]; };
int main() { printf("%d %d\n", (int) sizeof(S), (int) sizeof(W)); printf("%d %d %d %d %d\n", fib(7), g(6), over(3), (int) over(3L), h(uu)); }
