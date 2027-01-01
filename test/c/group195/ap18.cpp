extern "C" int printf(const char *, ...);
namespace n { int v[2] = { 2, 3 }; } int main() { int (&v)[2] = n::v; v[1] = 8; printf("%d\n", n::v[1]); }
