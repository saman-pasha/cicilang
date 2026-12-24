extern "C" int printf(const char *, ...);
namespace n { union U { double d; long l[3]; }; U v = { 1.5 }; int sz() { return sizeof(U); } }
namespace m { union U { short s; } v = { 7 }; union U w = { 8 }; int f(U *p) { return p->s + sizeof(U); } }
int main() { n::U a = n::v; m::U b = m::v; printf("%g %d %d %d %d %g %d\n", n::v.d, n::sz(), m::v.s, m::f(&m::w), (int) sizeof(n::U), a.d, b.s); }
