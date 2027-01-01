// std::iter_swap, std::swap_ranges and std::partition_copy
#include <algorithm>
#include <cstdio>
#include <iterator>
#include <vector>
static std::vector<int *> make() { int x = 42; int *ps[1] = {&x}; std::vector<int *> v(1); std::swap_ranges(v.begin(), v.end(), ps); return v; }
static std::vector<int *> make2() { int x = 42; int *ps[1] = {&x}; std::vector<int *> v(1); std::iter_swap(v.begin(), ps); return v; }
static int clobber() { volatile int a[16]; for (int i = 0; i < 16; i++) a[i] = 7; return a[3]; }
int main() { auto v = make(); auto w = make2(); int c = clobber(); std::printf("%d %d %d\n", *v[0] == 42, *w[0] == 42, c); return 0; }
