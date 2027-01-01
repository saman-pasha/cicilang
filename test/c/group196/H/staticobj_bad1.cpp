// a borrow of a static local's element read after a call that may move the elements (1.6.214)
#include <cstdio>
#include <vector.pl>
struct Bag { vector<int> v; int n; Bag() : n(0) {} void add(int x) { push(v, x); n++; } };
int main() { static Bag g; g.add(1); int *p = &g.v[0]; g.add(2); std::printf("%d\n", *p); return 0; }
