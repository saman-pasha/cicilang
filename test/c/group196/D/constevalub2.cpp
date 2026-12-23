// ... in an assertion, an enumerator, a function of several statements, a nested call (1.6.196)
constexpr int f(int x) { return x + 1; }
constexpr bool tf(bool b, int n) { return b && n + 1 > n; }
constexpr int w(int n) {
  int r = 1;
  for (int i = 0; i < n; i++)
    r *= 10;
  return r;
}
constexpr bool t1 = tf(true, 2147483647), t0 = tf(false, 2147483647);
constexpr int gt = f(f(2147483646));
static_assert(f(2147483647) < 0);
enum { E1 = f(2147483647) };
constexpr int up(int a) { int i = a; i++; return i; }
constexpr int pu = up(2147483647);
constexpr int p9 = w(9);
constexpr int p10 = w(10);
static_assert(w(3) == 1000 && w(10) != 0, "w");
static_assert(sizeof(f(2147483647)) == 4 && (true || f(2147483647) < 0));
constexpr int hh(int x) { return f(x) + f(0); }
constexpr int hq = hh(2147483647);
int main() {
  static_assert(w(11) == 5);
  constexpr int sh = f(1 << 30) + f(0);
  return sh == p9;
}
