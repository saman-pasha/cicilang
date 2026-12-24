// ... nor one whose instance has no clone (1.6.214)
#include <cstdio>
#include <cstdlib>
#include <vector.pl>
struct Bag { vector<own int *> v; int n; Bag() : n(0) {} };
int main() { Bag a; Bag b = a; std::printf("%d\n", b.n); return 0; }
