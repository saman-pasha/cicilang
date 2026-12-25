struct X { X() = delete; int k; };
struct M { X x; };
struct Y {
  M m;
  Y() {}
};
struct A : X {
  int q;
  A() : q(1) {}
};
struct B : M {
  B() {}
};
int main() { return 0; }
