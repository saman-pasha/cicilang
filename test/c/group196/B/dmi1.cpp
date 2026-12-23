// a default member initializer's words, at the class and at each use, with clang++'s notes (1.6.196)
struct A {
  signed char c = 300;
  int d = 1.5;
};
struct B {
  B() = default;
  signed char c = 301;
  int d = 2.5;
};
struct C {
  C() {}
  signed char c = 302;
  int d = 3.5;
  C(int) {}
};
struct D {
  D();
  signed char c = 303;
  int d = 4.5;
};
D::D() {}
struct E {
  signed char c = 304;
  int d = 5.5;
};
struct F {
  E e;
  int x = 6.5;
};
int f() { A a; return a.c; }
int f2() { A a; B b; return a.c; }
int main() {
  B b;
  C c;
  C c1(1);
  A a2;
  F f;
  A a3{};
  E e2 = {1};
  E e3{};
  return b.c;
}
