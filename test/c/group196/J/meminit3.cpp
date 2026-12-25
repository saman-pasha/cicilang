// member initializers that name no member and no base (1.6.214)
struct S { int a; }; struct S2 { S2(int); }; typedef int T1; enum E0 { e0 };
struct C { C() : y(1) { } int x; };
struct D : S { D() : zz(1) { nosuch(); } };
struct F { F() : S(1) { } };
struct G : S { G() : S2(1) { } static int st; };
struct H { H() : st(1), x(2) { } static int st; int x; };
struct K { K() : f(1) { } int f(); };
struct L : S { L() : T1(1) { } };
struct M { int a; M() : a(1), a(2), b(3), c(4) { } };
struct N { N(); int k; };
N::N() : q(1) { return nosuch; }
struct O { O() : e0(1) { } };
int f() { struct R { R() : u(1) { } int t; };
  return nosuch; }
