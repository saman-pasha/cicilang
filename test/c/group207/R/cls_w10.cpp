struct A { virtual void g() = delete; virtual void h() = delete; };
struct B : A {
  void g() override { }
  void h() override = delete; };
