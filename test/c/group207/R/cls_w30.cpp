struct A { void f() {} int k; static int s; static void g() { } };
int main() {
  auto p = &(A::f);
  auto q = &(A::k);
  auto r = &(A::s); auto t = &A::f; auto t2 = &(A::g);
  A::f;
  A::k;
  (A::f)();
  A::f();
  int z = A::k; void (A::*m)() = (&A::f); }
