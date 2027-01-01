extern "C" int printf(const char *, ...);
// a function that overrides a later base's alone is dispatched through the class too
struct A { virtual int f() { return 1; } int a = 7; }; struct B { virtual int g() { return 2; } virtual int g(int) { return 3; } int b = 8; };
struct C : A, B { int g() override { return a + b; } int g(int) override { return 30; } };
struct D : C { int g() override { return 100 + b; } int g(int k) override { return 200 + k; } };
int call(C *c) { return c->g() * 1000 + c->g(5); }
int main() { C c; D d; printf("%d %d\n", call(&c), call(&d)); C &r = d; B *q = &r; printf("%d %d %d\n", r.g(), r.g(1), q->g()); return 0; }
