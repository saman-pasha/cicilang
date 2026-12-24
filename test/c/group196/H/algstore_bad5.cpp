// std::iter_swap gives a container's element what the other place held
#include <algorithm>
#include <cstdio>
#include <vector>
static std::vector<int *> make() { int x = 42; int *ps[1] = {&x}; std::vector<int *> v(1); std::iter_swap(v.begin(), ps); return v; }
int main() { auto v = make(); std::printf("%d\n", *v[0] == 42); return 0; }
