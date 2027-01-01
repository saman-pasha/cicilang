extern "C" int printf(const char *, ...);
struct T { int a; }; T g1 = { 6 };
namespace n { struct T { long b; int f() { return 1; } } t = { 77 }; }
int main() { printf("%ld %d %d\n", n::t.b, n::t.f(), g1.a); }
