struct A { virtual void h(int) = delete; virtual void h(long) { } virtual operator int() = delete; virtual void q() = delete; };
struct B : A { void h(int) override = delete;
  void z() { q(); this->q(); } };
int main() { B b;
  b.h(1);
  b.h(2L);
  int k = b;
  auto p = &A::q;
  b.A::q(); }
