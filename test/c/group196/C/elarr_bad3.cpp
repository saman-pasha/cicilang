#include <vector>
struct Q { int i; }; struct P { int v; int a[2]; Q q[2]; };
int main() { std::vector<P> v(2); P &w = v[1]; int *p = &w.a[1]; v.push_back({}); return *p; }
