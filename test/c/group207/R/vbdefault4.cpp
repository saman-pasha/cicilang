// AN ABSTRACT CLASS OVER AN INDIRECT VIRTUAL BASE THAT IT DOES NOT MAKE (1.6.219)
extern "C" int printf(const char *, ...);
struct V { int v; V(int x) : v(x) {} };
struct B : virtual V { B() : V(1) {} };
struct A : B { A() {} virtual int f() = 0; virtual ~A() {} };
struct C : A { C() : V(2) {} int f() override { return v; } };
int main() { C c; printf("%d\n", c.f()); return 0; }
