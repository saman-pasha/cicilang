// 1.6.259: a class over a virtual base that has virtual bases of its own, its constructors in one unit and in another
extern "C" int printf(const char *, ...);
struct A { int a; A(int x = 1); virtual ~A(); virtual int f(); }; struct B : virtual A { int b; B(int x); ~B(); int f() override; }; struct C : virtual A { int c; C(); int f() override; }; struct D : B, C { int d; D(int x); int f() override; };
struct M : virtual B { int m; M(int x); int f() override; }; int um(); int ud();
struct N : virtual M { int n; N(int x); };
