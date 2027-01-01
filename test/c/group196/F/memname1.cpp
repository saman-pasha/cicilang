// a member that the class has not, by its address and in a decltype (1.6.214)
struct A { int v; int g(); }; struct B : A {}; template <class T> struct C { T t; };
int h1() { return &A::zip == nullptr; }
int h2() { auto p = &B::zip; return 0; }
void h3() { &C<int>::zip; }
void k(int A::*); void h4() { k(&A::zip); }
int A::*p = &A::zip;
int i1() { decltype(A::zip) x; return 0; }
int i2() { decltype(&A::zip) x; return 0; }
int i3() { return sizeof(&A::zip); }
int i4() { decltype(B::v) x = 1; int A::*q = &B::v; return x; }
