#include <cstdio>
constexpr int f(int a) { return a + 1; }
struct L { static constexpr int c5 = f(4); int a[c5]; int b[f(2)]; int c[c5 + f(1)]; static const int d; int e[sizeof(int)]; };
struct M { static constexpr int k[2] = { 3, 4 }; char a[k[1]]; };
struct P { int x, y; }; struct N { static constexpr P p{ 3, 4 }; char a[p.y]; };
int main() { printf("%d %d %d\n", (int) sizeof(L), (int) sizeof(M), (int) sizeof(N)); }
