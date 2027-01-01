struct A { int v; A(int); explicit A(const char *); A operator+(const A &) const; bool operator<(const A &) const; };
struct B { B(); operator int() const; explicit operator bool() const; };
struct C { C() = delete; C(int, int); };
void f(int &); void g(const A &); void h(A *);
void t(int i, const int ci, double d, int *p, const int *cp, A a, B b, const A ca) {
  A a1 = "x";
  A a2 = {"x"};
  A a3;
  int *q = cp;
  int &r = ci;
  int &r2 = 5;
  int &&r3 = i;
  double &r4 = i;
  f(ci);
  f(5);
  g("x");
  h(a);
  h(&ca);
  C c;
  C c2(1);
  bool bb = p + 1.5;
  auto l = [&](int x) { return x; }(1, 2);
}
