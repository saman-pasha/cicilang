struct foo { int v; }; enum E { e1 = 4 }; union U { int a; }; int bar(struct ::foo b) { return b.v; } struct ::foo g{ 2 }; enum ::E ge = e1; class ::foo *pg = &g;
namespace n { int foo = 1; int bar(struct ::foo b, enum ::E e, const union ::U &u) { return b.v + e + foo + u.a; } struct S { struct ::foo m; }; }
struct D : ::foo { struct ::foo f() { return *this; } }; int main() { D d; d.v = 5; struct ::foo l = d.f(); return bar(l) + n::bar(g, ge, U{ 1 }) - 13 + (pg->v - 2); }
