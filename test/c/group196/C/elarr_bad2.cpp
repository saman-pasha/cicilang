#include <vector>
struct Q { int i; }; struct P { int v; int a[2]; Q q[2]; };
int main() { std::vector<P> v(2); int *p = v[1].a; v.push_back({}); return *p; }
