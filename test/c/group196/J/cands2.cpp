struct A { A(int); A(int, char *); int v; };
struct B { B(const B &); B(int, int); };
struct C { C(int a); ~C(); };
struct D { D(const char *s); D(D &&); };
struct F { explicit F(int); };
int main() {
  A a;
  A a2(1, 2, 3);
  A a3("s");
  B b;
  C c;
  C c2(1, 2);
  D d;
  F f("x");
  return 0;
}
