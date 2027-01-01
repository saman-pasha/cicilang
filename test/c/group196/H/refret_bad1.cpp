// a local that owns returned by reference (1.6.214)
#include <cstdio>
#include <vector.pl>
struct Bag { vector<int> v; int n; void add(int x) { push(v, x); n++; } };
static Bag &bad() { Bag b = {}; b.add(1); return b; }
int main() { std::printf("%d\n", bad().n); return 0; }
