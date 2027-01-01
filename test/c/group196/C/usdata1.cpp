// 1.6.214: a class's using-declaration of a member of its base's base
struct A { int x = 2; int f() { return 1; } int f(int) { return 10; } }; struct B : A { int x = 4; int f() { return 3; } }; struct C : B { using A::x; using A::f; int k() { return x * 100 + B::x * 10 + f() + f(1); } }; struct D : C { int m() { return x; } };
int main() { C c; D d; return c.k() - 251 + c.x - 2 + d.m() - 2 + c.f() - 1 + (&d)->x - 2; }
