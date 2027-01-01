// a constructor's argument that a call gives (1.6.214)
#include <cstdio>
#include <vector.pl>
struct Bag { vector<int> v; int n; Bag(int k) : n(k) {} void add(int x) { push(v, x); n++; } };
static int f(int x) { return x; }
int main() { Bag a(f(3)); a.add(3); std::printf("%d\n", a.n); return 0; }
