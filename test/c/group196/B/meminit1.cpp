// a mem-initializer's braced values at their own lines, and a scalar's braced list in parentheses (1.6.196)
struct A {
  signed char a; float b; int c[2];
  A(int n) : a{
      n},
    b{
      16777217}, c{1,
      2} {}
  A() : a(3), b{2}, c{} {}
};
struct B { bool b; unsigned char u; B() : b{
   true}, u(
   {
   7}) {} };
struct C { int m; int *p; C() : m({}), p(nullptr) {} C(int) : m(1), p({nullptr}) {} };
int main() { A a; return a.a; }
