struct A { void q() = delete; operator int() = delete; }; struct B : A { };
int main() { B b;
  b.q();
  int k = b;
  auto p = &A::q; }
