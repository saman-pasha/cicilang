struct A { A(int) {} int x; }; struct B { int y; private: int x; }; struct C { virtual void f(); int x; }; struct D { int x; D() = default; }; struct V { }; struct E : virtual V { int x; };
int main() { A a{.x = 1};
  B b{.y = 1};
  C c{.x = 1};
  D d{.x = 1};
  A e = {.x = 1};
  E g{.x = 1};
  auto f = A{.x = 1}; }
void h(A); void k() { h({.x = 1}); }
