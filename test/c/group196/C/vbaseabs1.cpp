struct A2 { A2(int x) : x(x) {} int x; };
struct B2 : virtual A2 { virtual int f() = 0; int b = 18; };
struct C2 : B2 { C2() : A2(15) {} int f() { return x; } };
int g() { C2 c; return c.f() + c.b; }
