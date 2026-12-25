// ... a swap of what may throw
#include <cstdio>
#include <utility>
struct P { int k; P(int a) : k(a) {} P(const P &o) : k(o.k) { if (k > 9) throw 1; } P &operator=(const P &o) { k = o.k; return *this; } };
static void f(own int *t, P &a, P &b) { std::swap(a, b); std::printf("%d\n", *t); delete t; }
int main() { P a(1), b(2); f(new int(3), a, b); return 0; }
