struct __attribute__((noinline)) A final { int a; };
class __attribute__((cold)) B final { int a; };
struct C { int a; };
struct __attribute__((noinline)) D final : C { int b; };
struct E final { int a; } __attribute__((cold));
struct E2 { int a; } __attribute__((cold));
struct S {
  int f(int) __attribute__((packed));
  __attribute__((packed)) int g(int) { return 1; }
  __attribute__((unsed)) int h(int) { return 1; }
  static int k(int) __attribute__((packed));
  virtual int v(int) __attribute__((packed));
  S() __attribute__((packed));
  ~S() __attribute__((packed));
  int operator+(int) __attribute__((packed));
  operator int() __attribute__((packed));
  friend int fr(int) __attribute__((packed));
};
