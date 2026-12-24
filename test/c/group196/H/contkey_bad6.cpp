// the elements turned about: the last push is no more the last
#include <algorithm>
#include <cstdio>
#include <vector>
int main() { int a = 1; std::vector<int *> v; v.push_back(&a); { int b = 2; v.push_back(&b); std::reverse(v.begin(), v.end()); v.pop_back(); } std::printf("%d\n", *v[0]); return 0; }
