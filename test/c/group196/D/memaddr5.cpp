extern "C" int printf(const char *, ...);
struct B2 { virtual int f() const { return 1; } int d = 5; }; struct M2 : virtual B2 {}; struct O2 : virtual B2 { int f() const override { return 2; } }; struct T2 : M2, O2 {};
int two() { T2 t; int (T2::*q)() const = &T2::f; return (t.*q)(); }
int main() { printf("%d\n", two()); extern int three(); three(); return 0; }
struct A3 { int a = 4; int g() { return a; } }; struct P3 : A3 { virtual int f() { return a + 40; } }; struct Q3 : P3 { int f() override { return a + 50; } };
int three() { Q3 q; A3 &r = q; int (A3::*p)() = static_cast<int (A3::*)()>(&P3::f); int (A3::*s)() = &A3::g; return printf("%d %d\n", (r.*p)(), (r.*s)()); }
