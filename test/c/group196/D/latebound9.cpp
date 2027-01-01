#include <cstdio>
constexpr int f(int a) { return a + 1; }
struct K { int v; constexpr K(int a) : v(a) { } constexpr int get() const { return v * 2; } static constexpr int s(int x) { return x + 5; } };
constexpr K k1(3);
struct L { int a[k1.get()]; int b[K::s(1)]; int c[K(2).get()]; int d[k1.v]; };
struct M { static constexpr int ownf(int x) { return x + 1; } static constexpr int n = 4; int a[n]; char b[sizeof(int[n])]; };
struct N { enum E { p = 2, q = p * 3 }; int a[q]; static const int z = 5; int b[z]; };
namespace ns { constexpr int g() { return 3; } constexpr int h = g(); } struct P { int a[ns::g()]; int b[ns::h]; };
constexpr int t[] = { 1, 2, 3 }; struct Q { int a[t[2]]; int b[sizeof(t) / sizeof(t[0])]; };
int main() { printf("%d %d %d %d %d\n", (int) sizeof(L), (int) sizeof(M), (int) sizeof(N), (int) sizeof(P), (int) sizeof(Q)); }
