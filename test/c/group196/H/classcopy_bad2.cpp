// ... nor one that holds one beside an instance's object (1.6.214)
#include <cstdio>
#include <cstdlib>
#include <vector.pl>
struct Bag { vector<int> v; own char *p; Bag() : p(nullptr) {} ~Bag() { std::free(p); } int n() const { return (int)len(v); } };
static int take(Bag b) { return b.n(); }
int main() { Bag a; std::printf("%d\n", take(a)); return 0; }
