extern "C" int printf(const char *, ...);
struct A { int f(const char *) { return 1; } virtual int f(int) { return 2; } virtual int g(int, int) = 0; int g(int, const char *) { return 3; } virtual ~A() {} };
struct B : A { int f(const char *) { return 11; } int f(int) override { return 12; } int g(int, const char *) { return 13; } int g(int, int) override { return 14; } };
struct C : B { int f(double) { return 21; } int g(int, long) { return 22; } };
struct D : C { int f(int) override { return 31; } };
int main() { B b; C c; D d; A *p[] = {&b, &c, &d}; for (A *a : p) printf("%d %d %d %d\n", a->f("x"), a->f(1), a->g(1, 2), a->g(1, "x")); B &r = d; printf("%d %d %d\n", r.f("x"), r.f(1), r.g(1, 2)); C &s = d; printf("%d %d\n", s.f(1), s.g(1, 2)); return 0; }
