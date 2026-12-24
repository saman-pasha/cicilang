#include <cev.h>
extern "C" int printf(const char *, ...);
int f(int a) { return CE::twice(a); }
int g(int a) { CE c(a); return c.v; }
int h(int a) { return CE(a).v; }
int main() { constexpr CE k(3); printf("%d %d %d\n", CE::twice(4), CE(5).v, k.get()); }
