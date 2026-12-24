// a vector that may have moved its block
#include <cstdio>
#include <vector>
int main() { std::vector<int> v{42}; int *p = &v[0]; for (int i = 0; i < 100; i++) v.push_back(i); std::printf("%d\n", *p == 42); return 0; }
