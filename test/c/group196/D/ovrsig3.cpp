extern "C" int printf(const char *, ...);
struct A { int a = 1; virtual int f(int x) { return a + x; } int f(const char *) { return -1; } virtual ~A() {} };
struct B : A { using A::f; int f(int x) override { return A::f(x) * 10; } };
struct BV : virtual A { using A::f; int f(int x) override { return A::f(x) * 10; } };
struct D : B {};
int main() { B b; BV v; D d; B &r = b; BV &w = v; D *p = &d; printf("%d %d %d\n", b.f(1), b.f("x"), r.f("x")); printf("%d %d %d\n", v.f(1), v.f("x"), w.f("x")); printf("%d %d %d\n", d.f("x"), p->f("x"), p->f(2)); return 0; }
