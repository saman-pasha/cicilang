// initpriority.cpp (1.6.103): GCC's init_priority -- globals of three priorities and of none, a constant initialization's
// destructor among them -- constructed in its order before main, the lower first and the unit's own after them, and
// destroyed after main in the reverse order, as clang++ orders them
#include <cstdio>
struct A { int v; A(int t) : v(t) { std::printf("make %d\n", v); } ~A() { std::printf("end %d\n", v); } };
struct C { int v; constexpr C(int t) : v(t) {} ~C() { std::printf("end const %d\n", v); } };
A z(9);
A c __attribute__((init_priority(300)))(3);
A b __attribute__((init_priority(200)))(2);
A a __attribute__((__init_priority__(101)))(1);
A b2 __attribute__((init_priority(200)))(22);
C k __attribute__((init_priority(150)))(7);
int main() { std::printf("main %d %d\n", z.v + c.v, k.v); }
