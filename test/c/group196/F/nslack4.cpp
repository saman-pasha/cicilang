#include "nslack4_h.h"
extern "C" int printf(const char *, ...);
namespace n { int f(int a) { return a + 100; } int y = 3; } namespace k { int gv = 6; int z(int) { return 50; } }
int z(int) { return 60; }
int main() { int f = ::f(3); int gv = ::gv; printf("%d %d %d %d %d %d %d\n", f, n::f(1), n::z(1), gv, k::gv, n::f2(1), k::z(1)); return ::f(1) + n::y; }
