struct B { int x; int y = 4; };
struct S { int a, b; };
struct C1 : B { C1() : B(3) {} };
struct C2 : S { C2() : S(3, 4) {} };
struct C3 : S { C3(S &s) : S(s) {} };
struct M { B b; M() : b(3) {} };
struct M2 { S b[2]; M2() : b{{1, 2}, {3, 4}} {} };
