// THE CONSTRUCTORS OF CLASSES OVER AN INDIRECT VIRTUAL BASE (1.6.219)
struct A { A(int) {} };
struct M {};
struct B
  : M,
    virtual A { B() : A(1) {} };
struct B2 : B { B2() : A(1) {} };
struct C :
  B2 { };
struct D : M,
  A { };
struct E : virtual A { };
struct F :
   E { };
struct G : B { G() = default; };
int main() {
  C c; D d; F f; G g;
  E e; const C *q = new const C;
  return 0;
}
