enum class EC { a, b }; struct S { S(int &&) {} int f(const int &) { return 1; } int h(double &&) { return 1; } }; struct A { const int &r; }; void v(const int &);
int main() {
  S s(3); EC e = EC::a;
  int &&r = EC::a;
  const int &q = EC::b;
  const int &w = e;
  const EC &ok = e;
  S t(EC::a);
  s.f(EC::a);
  s.f(e);
  s.h(EC::a);
  A a{EC::b};
  v(e);
  return 0;
}
