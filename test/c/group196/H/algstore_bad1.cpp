// a free library function that no table names stores nothing: std::transform's results into a returned vector
#include <algorithm>
#include <cstdio>
#include <iterator>
#include <vector>
static std::vector<int *> make() { int xs[2] = {42, 43}; std::vector<int *> v; std::transform(xs, xs + 2, std::back_inserter(v), [](int &x) { return &x; }); return v; }
static int clobber() { volatile int a[16]; for (int i = 0; i < 16; i++) a[i] = 7; return a[3]; }
int main() { auto v = make(); int c = clobber(); std::printf("%d %d\n", *v[0] == 42, c); return 0; }
