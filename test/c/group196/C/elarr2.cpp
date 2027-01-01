// ... each as a pointer (1.6.214)
#include <vector>
#include <cstdio>
struct Q { int i, z[2]; }; struct P { int v; int a[2]; Q q[2]; };
int main() { std::vector<P> v(2); v[1].a[1] = 7; int *p = &v[1].a[1], *q = &v.back().q[1].z[0], *r = v[0].a; *q = 3; *r = 4; std::printf("%d %d %d\n", *p, v[1].q[1].z[0], v[0].a[0]); }
