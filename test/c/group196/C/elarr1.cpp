// 1.6.214: the elements of an array member of a vector's, a map's element
#include <vector>
#include <cstdio>
#include <map>
#include <string>
struct Q { int i; }; struct P { int v; int a[2]; Q q[2]; char n[8]; const char *s; };
static int sum(const int *p, int n) { int t = 0; for (int i = 0; i < n; ++i) t += p[i]; return t; }
int main() { std::vector<P> v(2); v.reserve(8); v[1].a[1] = 7; int *p = v[1].a; v.push_back({1, {2, 3}, {}, "ab", "x"}); std::printf("%d %d %s\n", p[1], sum(v[2].a, 2), v[2].n); P &w = v[2]; w.a[0] = 5; int *r = &w.a[1]; *r = 9; std::printf("%d %s\n", sum(w.a, 2), w.n); for (auto &e : v) for (int &x : e.a) x++; v.clear(); v.push_back({3, {4, 5}, {}, "cd", "y"}); int *z = v[0].a + 1; std::printf("%d %d %s\n", *z, v[0].a[0], v.back().n); std::map<int, P> m; m[1].a[0] = 4; int *k = m[1].a; m[2].v = 1; m[3].v = 2; std::printf("%d %d\n", k[0], m[1].a[0]); int a[3] = {1, 2, 3}; int (&ra)[3] = a; int *t = ra; v.push_back({}); std::printf("%d\n", t[1]); }
