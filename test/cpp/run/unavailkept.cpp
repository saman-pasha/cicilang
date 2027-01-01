// WHAT THE RULES OF AN UNAVAILABLE MEMBER KEEP (1.6.104): a virtual call through the derived class whose override is not
// marked, a call through a base whose function is not marked beside a marked one of another name, the address of the
// override, and a static call of the derived class's function by its qualified name
#include <cstdio>
struct S {
  virtual int f() __attribute__((unavailable("no"))) { return 1; }
  virtual int g() { return 10; }
  virtual ~S() {}
};
struct T : S {
  int f() override { return 2; }
  int g() override { return 20; }
};
int main() {
  T t;
  S &s = t;
  int (T::*p)() = &T::f;
  std::printf("%d %d %d %d\n", t.f(), s.g(), (t.*p)(), t.T::f());
  return 0;
}
