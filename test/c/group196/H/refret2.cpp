// ... to a global (1.6.214)
#include <cstdio>
#include <vector.pl>
struct Bag { vector<int> v; int n; void add(int x) { push(v, x); n++; } };
static Bag g0;
static Bag &ref() { return g0; }
static Bag *ptr() { return &g0; }
int main() { ref().add(1); ptr()->add(2); std::printf("%d\n", g0.n); return 0; }
