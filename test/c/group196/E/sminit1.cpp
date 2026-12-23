// a static member's initializer in its class's scope
#include <cstdio>
struct M { static int k; static int f() { return k; } static int g; static int h; struct N { int z; }; static N nn; static const int e = 5; static int q; }; int M::k = 9; int M::g = M::f(); int M::h = f() + k; M::N M::nn = {f()}; int M::q = e + k; 
int main() { printf("%d %d %d %d\n", M::g, M::h, M::nn.z, M::q); }
