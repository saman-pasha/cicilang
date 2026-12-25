struct A { int v; A(int); explicit A(const char *); };
struct B { explicit B(int, int); explicit B(double); };
struct C { A a; int k; };
void g(A);
A r1() { return {"x"}; }
A r2() { return {3}; }
void t() {
  A a1 = {"x"};
  A a2{"x"};
  B b1 = {1, 2};
  B b2{1, 2};
  g({"x"});
  A ar[2] = {{"x"}, {3}};
  C c = {{"x"}, 1};
  A a3 = A{"x"};
  a1 = {"x"};
  a1 = {3};
}
