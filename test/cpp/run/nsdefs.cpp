// a namespace's functions, reopened and nested, the unnamed one's and the file's of one name: one definition each (1.6.74)
#include <cstdio>
namespace n { int f() { return 1; } namespace m { int f() { return 3; } } }
namespace n { int g() { return 2; } namespace m { int g() { return 4; } } }
namespace { int h() { return 5; } }
int f() { return 6; }
int main() { std::printf("%d %d %d %d %d %d\n", n::f(), n::g(), n::m::f(), n::m::g(), h(), f()); return 0; }
