// ... of a class with an own pointer (1.6.214)
#include <cstdio>
#include <cstdlib>
struct Bag { own int *v; int n; Bag(int k) : v((int *)std::malloc(4)), n(k) {} ~Bag() { std::free(v); } };
static int f(int x) { return x; }
int main() { Bag a(f(3)); std::printf("%d\n", a.n); return 0; }
