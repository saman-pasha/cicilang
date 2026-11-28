struct A { A(int) {} };
struct B : virtual A { B() : A(1) {} };
struct C : B { };
int main() {
  C *p = new C();
  delete p;
  return 0;
}
