// beside the file's function of the name
#include <cstdio>
struct M { static int k; static int f() { return k; } static int g; }; int M::k = 9; int M::g = f();
int f(int a) { return a; }
int main() { printf("%d\n", M::g); }
