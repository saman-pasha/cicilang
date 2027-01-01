// anonsym1.cpp's other unit: the same names, other bodies
namespace { int f(int a) { return a + 10; } int o = 30;
  struct S { int k; explicit S(int a); int s() { static int n = 200; return n++; } virtual int m(); virtual ~S() {} static int c; };
  S::S(int a) : k(a * 2) {} int S::m() { return k + 1000; } int S::c = 50;
  template <class T> T t(T a) { return a + 10; }
  inline namespace v1 { int g(int a) { return a + 400; } } }
namespace pub { namespace { int f(int a) { return a + 20; } } int use2() { return f(1); } }
int through(S &s) { return s.m() + S::c; }
int two() { S s(4); return f(o) + s.m() + through(s) + t(2) + s.s() + s.s() + g(1) + pub::use2(); }
