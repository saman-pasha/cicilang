#include <cstdio>
#include <vector>
#include <algorithm>
std::vector<int *> gen() { int x = 3; std::vector<int *> v(2); std::generate(v.begin(), v.end(), [&] { return &x; }); return v; }
int main() { auto v = gen(); std::printf("%zu\n", v.size()); return 0; }
