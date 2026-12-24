extern "C" int printf(const char *, ...);
namespace n { int f(int a) { return a + 100; } int f(int a, int b) { return a + b + 1000; } }
int main() { int f = ::f(3); printf("%d\n", f); }
