// C++'s base clause in C (1.6.214)
struct A { int a; };
struct B : public A {
  int b;
};
struct B x;
void f(void) { struct C : A { int b; }; int k = zz; }
struct D : A {
  int b;
  void f() { b = 3; }
};
int k = z2;
