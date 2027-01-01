// The type names that the rule of an unknown type name keeps (1.6.60): a block's typedef and alias, a local class and
// enumeration, a class declared and not defined, an elaborated name, a template's parameter in its instances, a member
// typedef, decltype, a typedef of a pointer to a function in a cast, a nested class, and a namespace's type
#include <cstdio>
struct Fwd;
class Fwd2;
namespace n { struct P { int v; }; typedef int I; }
struct O { struct N { int k; }; typedef long L; };
template <class T> struct B { typedef T type; T v; };
template <class T> static T twice(T x) { T y = x; typedef T U2; U2 z = y + x; return z; }
static int one(int k) { return k + 1; }
int main() {
  typedef int I;
  using J = long;
  I a = 1;
  J b = 2;
  struct Loc { int q; };
  enum Col { red, green };
  Loc l{3};
  Col c = green;
  Fwd *fp = 0;
  Fwd2 *fp2 = 0;
  struct Later *lp = 0;
  B<int>::type bt = 4;
  B<double> bd{1.5};
  O::N on{5};
  O::L ol = 6;
  n::P np{7};
  n::I ni = 8;
  decltype(a) d = 9;
  typedef int (*FP)(int);
  FP f = (FP) one;
  auto lam = [](int x) { return x * 2; };
  decltype(lam) lam2 = lam;
  std::printf("%d %ld %d %d %d %d %g\n", a, b, l.q, (int) c, fp == 0 && fp2 == 0, lp == 0, bd.v);
  std::printf("%d %d %ld %d %d %d %d %d %d\n", bt, on.k, ol, np.v, ni, d, f(10), twice(21), lam2(4));
  return 0;
}
