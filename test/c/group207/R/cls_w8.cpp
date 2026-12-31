struct A { virtual void f() {}
  virtual int g(int) const { return 1; } virtual void h() = 0; };
struct B : A { static void f() {}
  static int g(int) { return 1; }
  static void h(); };
struct C : A { static int g(long) { return 1; } };
struct D : B { static void f(); };
