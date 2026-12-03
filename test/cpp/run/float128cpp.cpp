// float128cpp.cpp -- GNU's __float128 in C++ (1.6.96): an overload of it beside double, a template's instance over it, an
// aggregate's member, a class's constructor and const member, the Q suffix, its text rounded once, a quad's bits, and GCC's
// alias of a function's Itanium name, whose parameter is `g'
#include <cstdio>
#include <cstring>
int f(double) { return 1; }
int f(__float128) { return 2; }
template <class T> T twice(T x) { return x + x; }
struct P { __float128 a; int k; };
static_assert(sizeof(P) == 32, "");
static_assert(alignof(__float128) == 16, "");
class W { __float128 v; public: W(__float128 x) : v(x) {} __float128 get() const { return v * 3; } };
__float128 half(__float128 x) { return x / 2; }
extern "C" __float128 half_alias(__float128) __attribute__((alias("_Z4halfg")));
int main() {
  __float128 q = 1.25Q, t = 0.1q;
  auto r = twice(q);
  P p{r, 3};
  W w(0.5Q);
  unsigned long long b[2];
  std::memcpy(b, &p.a, 16);
  std::printf("%d %d %d %.3f %016llx %d\n", f(1.0), f(q), (int)sizeof(r), (double)p.a, b[1], p.k);
  std::memcpy(b, &t, 16);
  std::printf("%016llx %016llx %.3f %.3f\n", b[1], b[0], (double)w.get(), (double)twice<__float128>(2.0Q));
  std::printf("%.3f\n", (double)half_alias(5.0Q));
  return 0;
}
