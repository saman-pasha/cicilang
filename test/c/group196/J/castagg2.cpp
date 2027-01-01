// a scalar cast to an aggregate whose first member takes it not, C++20's (1.6.218; [expr.static.cast]/4, [dcl.init.aggr]): each was built, an address's low bits in an int
enum E { A }; struct S { int e; int k; }; struct P { int *p; int k; }; struct Q { E e; }; struct D { int a; int b = 4; };
void f1() { S a = S("a"); }
void f2() { S a = (S)"a"; }
void f3() { P a = static_cast<P>(3); }
void f4() { Q a = (Q)3; Q b = Q(A); }
void f5() { D a = (D)"a"; D b = (D)3; D c = D(4); }
