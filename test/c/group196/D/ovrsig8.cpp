extern "C" int printf(const char *, ...);
struct A { virtual int f(int) const { return 1; } virtual int f(int) { return 2; } virtual int f(const char *) { return 3; } int g(int) const { return 4; } virtual int g(int) { return 5; } virtual ~A() {} };
struct B : A { int f(int) const override { return 11; } int f(int) override { return 12; } int f(const char *) override { return 13; } int g(int) override { return 15; } };
int main() { B b; A &a = b; const A &ca = b; int (A::*p)(int) const = &A::f; int (A::*q)(int) = &A::f; int (A::*r)(const char *) = &A::f; int (A::*s)(int) const = &A::g; int (A::*t)(int) = &A::g; printf("%d %d %d %d %d %d\n", (ca.*p)(1), (a.*q)(1), (a.*r)("x"), (ca.*s)(1), (a.*t)(1), (a.*p)(2)); return 0; }
