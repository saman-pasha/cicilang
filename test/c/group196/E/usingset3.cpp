extern "C" int printf(const char *, ...);
namespace a { int f(int) { return 1; } int x = 5; } namespace b { int f(double) { return 2; } }
namespace c { using a::f; int q0() { return f(1.5); } using b::f; int q() { return f(1) * 10 + f(2.5); } struct Z { int z() { return f(1.5); } }; }
using a::f; int u0() { return f(1.5); } using b::f; using a::x; int u1() { return f(1) * 10 + f(1.5) + x; } int g = f(2.5);
template <class T> int tq(T t) { return f(t); }
int main() { printf("%d %d %d %d %d %d %d %d\n", c::q0(), c::q(), c::Z().z(), u0(), u1(), g, tq(1), tq(1.5)); printf("%d %d\n", c::f(1), c::f(2.5)); }
int more() { return ::f(1) * 1000 + ::f(1.5) * 100 + c::f('a') * 10 + b::f(1); }
static int pr = printf("%d\n", more());
