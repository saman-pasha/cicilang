extern "C" int printf(const char *, ...);
struct B1 { int a = 1; virtual int f() { return a; } int nf() { return a; } }; struct B2 { int b = 2; virtual int g() { return b; } int ng() { return b; } }; struct D : B1, B2 { int d = 3; int g() override { return 20 + d; } }; struct E : B1, B2 {}; typedef int (B2::*Pg)();
int main() { D d; E e; Pg pg = &B2::g, pn = &B2::ng; int (B2::*q)() = &B2::ng; int B2::*pb = &B2::b; D *pd = &d; printf("%d %d %d %d %d %d %d\n", (d.*pg)(), (d.*pn)(), (e.*pg)(), (e.*q)(), (pd->*pg)(), (pd->*q)(), d.*pb + pd->*pb); return 0; }
