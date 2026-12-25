// ... a class's object of the file's
#include <cstdio>
#include <vector.pl>
struct Bag { vector<int> v; int n; Bag() : n(0) {} void add(int x) { push(v, x); n++; } };
static Bag g;
int main() { g.add(1); int *p = &g.v[0]; g.add(2); std::printf("%d\n", *p); return 0; }
