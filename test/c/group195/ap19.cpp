extern "C" int printf(const char *, ...);
namespace n { int v = 2; } int main() { { int &v = n::v; v = 8; } int v = 1; printf("%d %d\n", v, n::v); }
