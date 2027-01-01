// ... in C++20 they are the aggregate's (1.6.218; P0960)
#include <cstdio>
struct T { int a; int b; };
namespace n { struct Q { double d; }; }
union U { int i; double d; };
int main() {
  int i = 2;
  T t = T(4), u = static_cast<T>(5);
  n::Q q = static_cast<n::Q>(1.5), r = (n::Q)i;
  U v = (U)7;
  std::printf("%d %d %d %d %d %g %g %d\n", t.a, t.b, u.a, u.b, ((T)i).a, q.d, r.d, v.i);
  return 0;
}
