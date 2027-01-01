#include <cstdio>
struct A { int f() const { return 1; } int f() const volatile { return 2; } int g() { return 3; } int g() const { return 4; } int g() volatile { return 5; } };
int main() { A a; const A c{}; volatile A v; std::printf("%d %d %d %d %d\n", a.f(), c.f(), a.g(), c.g(), v.g()); return 0; }
