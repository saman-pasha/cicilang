extern "C" int printf(const char *, ...);
namespace n { int v = 2; int &r() { int &v = n::v; return v; } } int main() { n::r() = 9; printf("%d\n", n::v); }
