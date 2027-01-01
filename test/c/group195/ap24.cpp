extern "C" int printf(const char *, ...);
namespace n { int v = 2; } int f() { int &v = n::v; v += 3; return v; } int main() { int a = f(); int b = f(); printf("%d %d %d\n", a, b, n::v); }
