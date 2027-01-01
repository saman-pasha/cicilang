// ... a local's member through a local reference (1.6.214)
#include <cstdio>
#include <vector.pl>
struct Bag { vector<int> v; int n; void add(int x) { push(v, x); n++; } };
struct Box { Bag in; int k; };
static Bag &bad() { Box b = {}; Bag &r = b.in; return r; }
int main() { std::printf("%d\n", bad().n); return 0; }
