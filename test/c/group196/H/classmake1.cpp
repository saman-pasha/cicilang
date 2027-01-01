// a function that makes an object of such a class and returns it by its name (1.6.214)
#include <cstdio>
#include <vector.pl>
struct Bag { vector<int> v; int n; void add(int x) { push(v, x); n++; } int sum() const { int s = 0; for (size_t i = 0; i < len(v); i++) s += v[i]; return s; } };
static Bag make(int k) { Bag b; b.n = 0; b.add(k); return b; }
int main() { Bag c = make(4); c.add(1); std::printf("%d\n", c.sum()); return 0; }
