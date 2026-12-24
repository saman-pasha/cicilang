extern "C" int printf(const char *, ...);
int f(int a) { return a + 100; } int f(int a, int b) { return a + b + 1000; }
namespace n { typedef long f; }
int main() { int f = n::f(3); printf("%d\n", f); }
