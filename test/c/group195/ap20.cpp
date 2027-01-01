extern "C" int printf(const char *, ...);
namespace n { struct S { int a; } v = { 2 }; } int main() { n::S &v = n::v; v.a = 8; printf("%d\n", n::v.a); }
