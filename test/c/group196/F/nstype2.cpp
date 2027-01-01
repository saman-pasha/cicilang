extern "C" int printf(const char *, ...);
int f(int) { return 1; } int f(double) { return 2; } struct Z { int v; Z(int a) : v(a) {} }; Z c(long) { return Z(1); }
namespace n { typedef long f; using g = char; enum c { A, B }; }
int main() { printf("%d %d %d\n", (int)sizeof(n::f(3)), (int)n::g(321), (int)n::c(1)); auto x = n::f(3.7); printf("%ld %d\n", x, (int)sizeof x); }
