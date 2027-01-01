// ... a parameter's member (1.6.214)
#include <cstdio>
#include <vector.pl>
struct Bag { vector<int> v; int n; void add(int x) { push(v, x); n++; } };
struct Box { Bag in; int k; Bag &get() { return in; } };
static Bag &bad(Box b) { return b.in; }
int main() { Box x = {}; std::printf("%d\n", bad(x).n); return 0; }
