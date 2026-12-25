#include <stdio.h>
struct A { int a = 1; virtual int f(int) { return a; } virtual int h(int) const { return 3; } virtual ~A() {} };
struct B { int b = 10; virtual int f(char) { return b; } virtual ~B() {} };
struct D : A, B { int f(char) override { return a + b + 100; } int h(int) { return 30; } }; struct E : D { int f(char) override { return 999; } int h(int) const override { return 4; } }; struct F : A { int f(char) { return 5; } };
int main() { E e; D &r = e; const A &c = e; F f; F &q = f; A &p = f; printf("%d %d %d\n", r.f('x'), r.h(1), c.h(1)); printf("%d %d\n", q.f('x'), p.f('x')); }
