// a deprecated member of an instance's object, of a container's element, through a macro, and a block's object (1.6.196)
#include <vector>
struct S { [[deprecated("a")]] int a = 1; [[deprecated("f")]] int f() const { return 1; } };
#define USE(x) ((x).a)
#define CALL(x) x.f()
template <class T> struct W { T t; };
int g(std::vector<S> &v, W<S> w) {
  int r = v[0].a;
  for (auto &x : v) r += x.a;
  r += w.t.a + w.t.f();
  r += USE(v[0]);
  r += CALL(w.t);
  [[deprecated("loc")]] int loc = 3;
  r += loc;
  return r;
}
