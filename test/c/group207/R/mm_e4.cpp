struct A { int v; int g(); };
int i1() { decltype(A::zip) x; return 0; }
int i2() { decltype(&A::zip) x; return 0; }
