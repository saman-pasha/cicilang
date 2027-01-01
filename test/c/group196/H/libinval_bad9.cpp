// a reference into a vector that was cleared
#include <cstdio>
#include <vector>
int main() { std::vector<int> v{1, 2}; const int &a = v[1]; v.clear(); std::printf("%d\n", a); return 0; }
