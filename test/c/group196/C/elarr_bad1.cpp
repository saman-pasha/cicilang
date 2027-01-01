#include <vector>
struct P { int v; int a[2]; };
int main() { std::vector<P> v(2); int *p = &v[1].a[1]; v.push_back({1, {2, 3}}); return *p; }
