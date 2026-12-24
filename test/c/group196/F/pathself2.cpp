extern "C" int printf(const char *, ...);
namespace a { int f(int x) { return x + 1; } int f(double) { return 2; } template <class T> int g(T) { return sizeof(T); } int h(int x) { return x; } int v = 9; }
namespace n { using a::f; using a::g; using a::h; using a::v; }
namespace b = n;
int main() { int f = n::f(3); int g = n::g(4.0); int h = n::h(5); int f2 = n::f(1.5) + b::f(1); int v = n::v; { int f = n::f(f = 3); printf("%d ", f); } printf("%d %d %d %d %d\n", f, g, h, f2, v); }
