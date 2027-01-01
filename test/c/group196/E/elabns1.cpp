extern "C" int printf(const char *, ...);
struct T { int a; T() : a(1) { } }; T g1;
namespace n { struct T { long b; T() : b(5) { } int f() { return 3; } }; struct T t; struct T u[2]; int g(struct T *p) { struct T k; return p->f() + k.b; } }
int main() { printf("%ld %d %d %ld %d\n", n::t.b, n::t.f(), g1.a, n::u[1].b, n::g(&n::t)); }
