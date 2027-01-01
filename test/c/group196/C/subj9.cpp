#define U __attribute__((unused_x))
struct S {
  int f() U { return 1; }
  int g() __attribute__((cold)) { return 1; }
  int g2() __attribute__((packed)) { return 1; }
  virtual ~S() __attribute__((packed)) {}
  S() __attribute__((packed)) {}
  S(int) __attribute__((packed)) : a(1) {}
  int a;
  operator bool() const __attribute__((packed)) { return true; }
};
int S2f() __attribute__((packed)) { return 1; }
template <class T> struct TS {
  int m __attribute__((cold));
  static int sm __attribute__((noinline));
  __attribute__((unsed)) T u;
  T f(T) __attribute__((packed));
};
template <class T> __attribute__((packed)) T g(T a) { return a; }
template <class T> struct __attribute__((cold)) Q { T a; };
TS<int> s;
