#include <string>
#include <cstdio>
struct S { int a; S(int k) : a(k) {} ~S() { std::printf("~%d\n", a); } };
template <class T> S f(T t) { return S(t); } namespace u { using ::f; }
template <class T> T &g(T &t) { return t; } namespace u { using ::g; }
template <class T> const T &h(const T &t) { return t; } namespace u { using ::h; }
template <class T> std::string k(T t) { return std::to_string(t); } namespace u { using ::k; }
int main() {
  { const S &f = u::f(3); std::printf("%d\n", f.a); }
  { S &&f = u::f(4); std::printf("%d\n", f.a); }
  { S f = u::f(5); std::printf("%d\n", f.a); }
  int x = 1; { int &g = u::g(x); g = 5; } std::printf("%d\n", x);
  { const int &h = u::h(x); x = 6; std::printf("%d\n", h); }
  { const std::string &k = u::k(77); std::printf("%s\n", k.c_str()); }
  { const long &h = u::h(x); x = 9; std::printf("%ld\n", h); }
  { const S &f = S(u::f(8).a); std::printf("%d\n", f.a); }
  return 0;
}
