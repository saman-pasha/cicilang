extern "C" int printf(const char *, ...);
namespace n { int f(int a) { return a; } int f(int a, int b) { return a + b; } }
int main() { long f = 2; { char f = n::f((int) sizeof f); printf("%d\n", f); } }
