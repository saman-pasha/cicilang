extern "C" int printf(const char *, ...);
namespace n { int v = 2; }
int main() { auto & v = n::v; v = 8; auto && z = n::v; z++; const auto & q = n::v; printf("%d %d\n", n::v, q); }
