extern "C" int printf(const char *, ...);
union U { int i; char c; }; U g = { 1 };
namespace n { union U { double d; long l[3]; }; U v = { 1.5 }; int sz() { return sizeof(U); } }
namespace m { union U { short s; } v = { 7 }; union U w = { 8 }; int f(U *p) { return p->s + sizeof(U); } }
int main() { printf("%d %g %d %d %d %d %d\n", g.i, n::v.d, n::sz(), (int) sizeof(U), m::v.s, m::f(&m::w), (int) sizeof(n::U)); }
