struct A { A(int) {} A(const A &) = default; };
struct B { B(int) {} B(const B &) = delete; B(char *) = delete; };
struct C { C(int, int) {} C(C &&) = default; C(const C &) = delete; };
struct D { D() = default; D(int, int); D(const D &) = default; };
struct E { E() = delete; E(int, int = 0) {} };
int main() {
  A a;
  B b;
  C c(1);
  D d(1);
  E e(1, 2, 3);
  A a2("x");
  B b2(1, 2);
  E e2("s");
  return 0;
}
