// ... in C++, where each operator over such a call walked it five times (1.6.214)
#include <cstdio>
typedef int F(int); typedef double D(); struct Ops { F *cb; D *d; }; int f(int x) { return x * 2; } double d() { return 1.5; } int kind(int) { return 1; } int kind(double) { return 2; } template <class T> int size(T) { return sizeof(T); }
int main() { F *g = f; D *h = d; Ops o = { f, d }; F &r = f; auto x = h(); printf("%d %d %d %d %d %d\n", kind(g(1)), kind(h()), kind(o.d()), size(o.cb(1)), kind(r(2)), (int)sizeof x); return g(1) - 1 - 1 + g(2) - 1 - 1 - 1 - 1 + g(3) - 1 - 1 - 1 - 1 + o.cb(1) - 1 - 1 - 1 - 1; }
