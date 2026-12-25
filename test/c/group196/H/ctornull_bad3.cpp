// ... and a field that it fills (1.6.214)
#include <cstdio>
#include <cstdlib>
struct Pair { own int *a; own int *b; Pair() : a(nullptr), b((int *)std::malloc(4)) {} ~Pair() { std::free(a); std::free(b); } };
int main() { Pair p; p.b = (int *)std::malloc(4); std::printf("%d\n", p.b != nullptr); return 0; }
