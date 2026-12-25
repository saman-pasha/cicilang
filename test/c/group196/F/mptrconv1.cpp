struct A { int j; void m(); double d; int j2; }; struct B { int *z; int j; B(int, int); void m(); }; struct D : A { int k; void n(); }; struct D2 : D { }; struct VB : virtual A {}; void ta(int A::*); void tf(void (A::*)()); typedef int I;
void f0() { int A::*p; p = &B::j; }
void f1() { int A::*p; p = &A::d; }
void f2() { ta(&B::j); }
void f3() { ta(&A::d); }
void f4() { tf(&B::m); }
int A::*f5() { return &B::j; }
const int A::*c1 = &A::j; int A::*c2 = c1;
void f7(int A::*p) { int B::*q = p; int *r = p; int i = p; p = 1; }
void f8(int A::*p, int D::*q) { p = q; q = p; bool b = p == q; bool c = p; if (p) { } }
