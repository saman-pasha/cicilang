extern "C" int printf(const char *, ...);
struct P { virtual int p() { return 5; } int pd = 6; };
struct I { virtual int f() { return 1; } virtual ~I() {} };
struct X : P, virtual I { int x = 2; int f() override { return 20 + x; } int p() override { return 50 + pd; } };
struct D : virtual X { int d = 3; virtual int g() { return 7 + d; } };
int main() { D d; I *i = &d; P *p = &d; X &x = d; printf("%d %d %d %d %d\n", d.f(), i->f(), p->p(), x.f(), d.g()); }
