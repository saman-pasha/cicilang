// writes of const members, from a member function, a lambda of it and through an object (1.6.214)
struct S {
  const int c = 5;
  int m;
  void f() { c = 1; }
  void g() { auto l = [this] { c = 2; }; }
};
void k(S *p) {
  p->c = 1;
  (*p).c--;
  auto l = [=] { p->c += 2; };
}
