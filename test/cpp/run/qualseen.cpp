#include <cstdio>
int f(int x, int y) { return x + y; }
int f(double x) { return 100; }
int g(int x) { return ::f(x) + ::f(x, 2); }
int f(int x) { return x + 1; }
namespace n { int h(double) { return 7; } }
int k(int x) { return n::h(x); }
namespace n { int h(int) { return 9; } }
int main() { std::printf("%d %d %d\n", g(1), k(1), ::f(1)); return 0; }
