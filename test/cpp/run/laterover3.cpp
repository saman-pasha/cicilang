// later overloads beside a global's initializer over two lines, a do's condition and a mem-initializer on a later line,
// and arrays of scalars and of records whose items the run time makes (1.6.74)
#include <cstdio>
int later(double) { return 1; }
int g =
  later(1);
int a = later(1), b =
  later(1);
static int t[2] = {
  later(1),
  later(2) };
int gv = 5;
int u[] = { gv, gv * 2, 3 };
const int c[3] = { gv + 1, 7 };
struct P { int x, y; };
P mk(int k) { return P{k, k + 1}; }
P ps[2] = { mk(1), { gv, 9 } };
struct S {
  int v;
  static int m[2];
  S()
    : v(later(1)) {}
};
int S::m[2] = { gv, later(3) };
int f() {
  int n = 0;
  do {
    n++;
  } while (later(1) == 1 && n < 5);
  return n;
}
int later(int) { return 2; }
int main() {
  S s;
  std::printf("%d %d %d %d %d %d %d\n", g, a, b, t[0], t[1], s.v, f());
  std::printf("%d %d %d %d %d %d %d %d %d %d %d\n", u[0], u[1], u[2], (int)(sizeof u / sizeof u[0]), c[0], c[1], c[2], ps[0].y, ps[1].x, S::m[0], S::m[1]);
  return 0;
}
