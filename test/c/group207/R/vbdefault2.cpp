// THE COPIES AND THE DESTRUCTORS OF CLASSES OVER AN INDIRECT VIRTUAL BASE (1.6.219)
struct A { A(int) {} A(const A &) = delete; };
struct B : virtual A { B() : A(1) {} B(const B &) : A(2) {} };
struct C : B { C() : A(3) {} };
struct Dt { ~Dt() = delete; };
struct E : virtual Dt { E(); ~E(); };
struct F : E { F(); };
void g(C &c) { C d = c; (void) d; }
struct G { G &operator=(const G &) = delete; };
struct H : virtual G { H &operator=(const H &) { return *this; } };
struct I : H { int k; };
void k(I &a, I &b) { a = b; }
void h(F *p) { delete p; }
int main() { return 0; }
