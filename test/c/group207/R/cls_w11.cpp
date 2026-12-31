struct A { virtual void h() = delete; virtual void p() = 0; };
struct B : A { void h() override = delete; void p() override { } };
int main() { B b;
  b.h();
  A &a = b; a.h();
  A c; }
