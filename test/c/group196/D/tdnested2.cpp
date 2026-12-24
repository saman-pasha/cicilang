#include <cstdio>
struct B { int b; int g() { return b; } };
struct : B { int a; } x;
struct A { struct : B { int a; } y; typedef enum { u1 = 7, u2 } EU; EU eu; typedef enum E { e1 = 3 } E, *EP; E e; EP ep; enum { z = 5 }; typedef enum class SC { q = 6 } SC; SC sc; };
int main() { struct : public B { int c = 2; int h() { return b + c; } } l; l.b = 4; x.b = 5; A a; a.y.b = 6; a.e = A::e1; a.eu = A::u2; a.ep = &a.e; a.sc = A::SC::q;
  printf("%d %d %d %d %d %d %d %d\n", l.h(), x.g(), a.y.g(), *a.ep, a.eu, A::u1, A::z, (int) a.sc); }
