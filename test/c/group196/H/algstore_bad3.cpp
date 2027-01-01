// FLAGS: -std=c++20
// std::ranges::copy and std::ranges::fill
#include <algorithm>
#include <cstdio>
#include <vector>
static std::vector<int *> make() { int x = 42; std::vector<int *> v(1); std::ranges::fill(v, &x); return v; }
static std::vector<int *> make2() { int x = 42; std::vector<int *> s{&x}, v(1); std::ranges::copy(s, v.begin()); return v; }
static int clobber() { volatile int a[16]; for (int i = 0; i < 16; i++) a[i] = 7; return a[3]; }
int main() { auto v = make(); auto w = make2(); int c = clobber(); std::printf("%d %d %d\n", *v[0] == 42, *w[0] == 42, c); return 0; }
