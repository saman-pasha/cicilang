struct A { A(int) {} };
struct B : virtual A { B() : A(1) {} };
struct C : B { };
int main() {
  C c;
  (void)c;
  return 0;
}
