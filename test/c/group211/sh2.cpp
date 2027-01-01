extern "C" int printf(const char *, ...);
namespace n { int f(int a) { return a + 100; } int f(int a, int b) { return a + b + 1000; } } namespace m { int g(int a) { return a; } }
int main() { int f = m::f(3); printf("%d\n", f); }
