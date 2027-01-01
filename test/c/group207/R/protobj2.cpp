// A PROTECTED STATIC FUNCTION AND AN ENUMERATOR THROUGH A BASE'S OBJECT (1.6.219)
#include <cstdio>
struct Base { protected: int secret = 3; static int st; static int sg() { return 4; } static int sg(int a) { return a; } int ng() { return 1; } int mg() { return 1; } static int mg(int a) { return a; } enum E { e1 = 7 }; typedef int T; };
int Base::st = 2;
struct Derived : Base { int p(Base &b, Derived &d) { return b.st + b.sg() + b.sg(3) + d.secret + d.ng() + b.e1 + b.mg(5) + Base::sg() + ng(); } int q(Base *b) { return b->sg() + b->st; } };
int main() { Derived d; Base b; std::printf("%d %d\n", d.p(b, d), d.q(&b)); return 0; }
