int g(int x) { return x + 1; }
int g(double x) { return x * 10; }
template <class T> T h(T x) { return x; }
template <class T, class U> T k(T x, U y) { return x; }
int k(double x) { return x; }
int kk(int x) { return x; }
template <class T> T kk(T x, T y) { return x; }
int kk(double x) { return x; }
struct S { static int s(int); static int s(char); int m(int); int m(char); template <class T> static int t(T); };
int c;
auto q1 = g;
const auto &q2 = g;
int main() {
  auto q = h;
  auto *r = &g;
  const auto n1{g};
  auto w = S::s;
  auto u = &S::m;
  auto v = S::t;
  auto x = k;
}
int f1() {
  int (*p)(int);
  p = c ? g : g;
  g + 1;
  1 + h;
  k - 1;
  kk - 1;
  g == g;
  h;
  return 0;
}
