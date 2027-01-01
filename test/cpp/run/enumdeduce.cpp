// C++'s enums and class template argument deduction (1.6.111): an enum of no fixed type promotes by its values' bits
// ([conv.prom]/3), an enumerator is of its enum's type, an unnamed enum's that a typedef names too ([dcl.enum]/5), a deduction
// guide that is no template wins over a template's where it takes the arguments exactly ([over.match.best]), and a global's
// class template arguments are deduced as a local's ([dcl.type.class.deduct]).
#include <cstdio>
enum V { V0 = 5, V1 = 0xFFFFFFFF };
enum W { W0 = -1, W1 = 0x7FFFFFFF };
enum X { X0, X1 = 0x100000000LL };
enum Y { Y0, Y1 };
typedef enum { A0, A1 } AT;
static int f(AT a) { return a == A1 ? 10 : 20; }
static int f(int) { return 30; }
template <class T> struct Box { T v; Box(T x) : v(x) {} };
template <class T> Box(T) -> Box<T>;
struct Tag { int n; int m; operator int() const { return n; } };
Box(Tag) -> Box<int>;
Box(long) -> Box<char>;
Box gb{5};
Box gc(6.5);
Box gd = 7L;
int main() {
  int m1 = -1;
  V v = V1; W w = W1; X x = X1; Y y = Y1;
  int r1 = V1 > m1, r2 = v > m1, r3 = w > m1, r4 = x > m1, r5 = X1 > m1;
  std::printf("%d %d %d %d %d\n", r1, r2, r3, r4, r5);
  std::printf("%lld %lld %lld\n", (long long)-v, (long long)-y, (long long)-x);
  std::printf("%d %d %d\n", (int)sizeof(+v), (int)sizeof(+x), (int)sizeof(V1 + 0));
  std::printf("%d %d %d\n", f(A0), f(A1), f(1));
  Box q(Tag{9, 1}); Box s(3); Box u(3L);
  std::printf("%d %d %d %d\n", q.v, (int)sizeof(q), (int)sizeof(s), (int)sizeof(u));
  std::printf("%d %d %d %g %d\n", gb.v, (int)sizeof(gb), (int)sizeof(gc), gc.v, (int)sizeof(gd));
  return 0;
}
