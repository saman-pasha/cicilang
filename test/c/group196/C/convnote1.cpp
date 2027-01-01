struct S { int a; }; struct N { operator S() const; explicit operator int() const; int a; }; struct M : N { operator N *(); };
void f(N n, M m, const N &c) {
  int i = n;
  int j = m;
  double d = c;
  int *p = m;
  if (S{1}.a) {}
}
