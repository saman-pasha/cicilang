extern "C" int printf(const char *, ...);
namespace n { int v = 2; } int main() { const int &v = n::v; n::v = 7; printf("%d %d\n", v, n::v); }
