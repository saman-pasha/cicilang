// A using-declaration beside the file's own overloads of the name (1.6.71): `f(1)' calls N::f and `f(1, 2)' the file's, where
// every later `f' was renamed to N's key and `f(1, 2)' refused
#include <cstdio>
namespace N { int f(int x) { return x; } int g(double d) { return (int)d; } }
using N::f;
using N::g;
int f(int x, int y) { return x + y; }
int g(int k) { return k * 10; }
int main() { std::printf("%d %d %d %d\n", f(1), f(1, 2), g(2.5), g(3)); return 0; }
