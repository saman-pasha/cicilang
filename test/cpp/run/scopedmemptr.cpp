// a pointer to a member of a class that the declarator names through a scope (1.6.171): `T (n2::D::*)' in the namespace that
// holds n2, a data member's and a member function's, as a parameter, in a prototype and in its definition, and a prototype by
// one spelling of the class before a definition, out of the namespace, by another
extern "C" int printf(const char *, ...);
namespace n1 { struct T { int v; }; namespace n2 { struct D { int w; T t; int get(int); }; }
  int g3(T (n2::D::*));
  int g4(int n2::D::*p, n2::D &d) { return d.*p; }
  int g5(int (n2::D::*f)(int), n2::D &d) { return (d.*f)(2); }
  int n2::D::get(int x) { return w + x; }
  int g3(T (n2::D::*p)) { n2::D d{1, {7}}; return (d.*p).v; }
  int g6(int (n1::n2::D::*f)(int), int n1::n2::D::*p) { n2::D d{10, {0}}; return (d.*f)(1) + d.*p; }
  int g7(int n2::D::*, int (n2::D::*)(int));
}
int n1::g7(int n1::n2::D::*p, int (n1::n2::D::*f)(int)) { n1::n2::D d{20, {0}}; return (d.*f)(1) + d.*p; }
int main() { n1::n2::D d{3, {4}}; printf("%d %d %d %d %d\n", n1::g3(&n1::n2::D::t), n1::g4(&n1::n2::D::w, d), n1::g5(&n1::n2::D::get, d), n1::g6(&n1::n2::D::get, &n1::n2::D::w), n1::g7(&n1::n2::D::w, &n1::n2::D::get)); return 0; }
