// std::for_each whose function stores, std::tie's assignment
#include <algorithm>
#include <cstdio>
#include <tuple>
#include <vector>
static std::vector<int *> make() { int x = 42; std::vector<int *> v(1); std::for_each(v.begin(), v.end(), [&](int *&p) { p = &x; }); return v; }
struct R { int *p; int n; };
static R make2() { int x = 42; R r; std::tie(r.p, r.n) = std::make_tuple(&x, 1); return r; }
static int clobber() { volatile int a[16]; for (int i = 0; i < 16; i++) a[i] = 7; return a[3]; }
int main() { auto v = make(); auto w = make2(); int c = clobber(); std::printf("%d %d %d\n", *v[0] == 42, *w.p == 42, c); return 0; }
