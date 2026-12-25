struct B2 {
  static constexpr int f() { return 1; }
  template <class T> static constexpr int t(T a) { return a; }
  int g() { static_assert(f() == 1); constexpr int k = f(); int a[f()]; switch (k) { case f(): return 3; } return 2 + a[0]; }
  int h() { static_assert(t(3) == 3); static_assert(late() == 5); return 0; }
  static constexpr int late() { return 5; }
  constexpr int c() const { return 4; }
  constexpr B2() {}
  int i() { static_assert(B2().c() == 4); constexpr B2 b; static_assert(b.c() == 4); return 0; }
};
int main() { B2 b; return b.g() - 3 + b.h() + b.i(); }
