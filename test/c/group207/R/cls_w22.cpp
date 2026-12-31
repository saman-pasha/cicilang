struct A { int x;
  A() : A(1) {}
  A(int) : A() {} };
struct B { B(int k) : B(k) {} };
struct C { C() : C(1) { }
  C(int) : C('a') { }
  C(char) : C(1.5) { }
  C(double) : C(1) { }
  C(long) : C() { }
  C(short) : C(3u) { } C(unsigned) { } };
struct D { D(); D(int); D(char) { } };
D::D() : D(1) { }
D::D(int) : D() { }
template <class T> struct E { E() : E(1) { } E(int) : E() { } }; E<int> e;
int main() { A a; B b(1); C c; D d; }
